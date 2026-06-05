import Foundation
import Synchronization

final class URLSessionWebSocketNetworkTask: WebSocketNetworkTask {

    // MARK: - Properties
    private let request: Result<URLRequest, SwiftNetworkingError>
    private let session: URLSession
    private let delegate: TaskDelegate

    private let underlying: Mutex<URLSessionWebSocketTask?> = Mutex(nil)
    private let statusLock: Mutex<NetworkTaskStatus> = Mutex(.created)
    private let eventsContinuation: AsyncStream<WebSocketTaskEvent>.Continuation

    let events: AsyncStream<WebSocketTaskEvent>

    var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(
        urlRequest: Result<URLRequest, SwiftNetworkingError>,
        session: URLSession,
        pinning: CertificatePinning? = nil
    ) {

        self.request = urlRequest
        self.session = session
        (events, eventsContinuation) = AsyncStream.makeStream()
        self.delegate = TaskDelegate(
            eventsContinuation,
            pinning: pinning
        )
    }

    // MARK: - Lifecycle
    func resume() {

        let task: URLSessionWebSocketTask

        switch request {
        case let .success(urlRequest):
            task = session.webSocketTask(with: urlRequest)
        case .failure:
            transition(to: .failed)
            eventsContinuation.finish()
            return
        }

        task.delegate = delegate
        underlying.withLock { $0 = task }
        transition(to: .running)
        task.resume()
    }

    func close(
        with code: WebSocketCloseCode,
        reason: Data?
    ) {

        delegate.isClosing.withLock { $0 = true }
        underlying
            .withLock { $0 }?
            .cancel(
                with: code.urlSessionCloseCode,
                reason: reason
            )
        transition(to: .cancelled)
        eventsContinuation.yield(.closed(code, reason: reason))
        eventsContinuation.finish()
    }

    // MARK: - Messaging
    func send(_ message: WebSocketMessage) async throws(SwiftNetworkingError) {

        let task = try activeTask()

        do {
            try await task.send(message.urlSessionMessage)
        } catch {
            throw .transport(error)
        }
    }

    func receive() async throws(SwiftNetworkingError) -> WebSocketMessage {

        let task = try activeTask()
        let message: URLSessionWebSocketTask.Message

        do {
            message = try await task.receive()
        } catch {
            if delegate.isClosing.withLock({ $0 }) {
                throw .cancelled
            }

            throw .transport(error)
        }

        return try WebSocketMessage(message)
    }

    func sendPing() async throws(SwiftNetworkingError) {

        let task = try activeTask()
        let pingState = Mutex<PingState>(PingState())
        let result: Result<Void, SwiftNetworkingError> = await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                let proceed = pingState.withLock { state -> Bool in
                    guard !state.cancelled else {
                        return false
                    }

                    state.continuation = continuation
                    return true
                }

                guard proceed else {
                    continuation.resume(returning: .failure(.cancelled))
                    return
                }

                task.sendPing { error in
                    let pendingContinuation = pingState.withLock { state in
                        let pendingContinuation = state.continuation
                        state.continuation = nil
                        return pendingContinuation
                    }

                    if let error {
                        pendingContinuation?.resume(returning: .failure(.transport(error)))
                    } else {
                        pendingContinuation?.resume(returning: .success(()))
                    }
                }
            }
        } onCancel: {
            let pendingContinuation = pingState.withLock { state -> CheckedContinuation<Result<Void, SwiftNetworkingError>, Never>? in
                state.cancelled = true
                let pendingContinuation = state.continuation
                state.continuation = nil
                return pendingContinuation
            }

            pendingContinuation?.resume(returning: .failure(.cancelled))
        }

        try result.get()
    }

    // MARK: - Helpers
    private func activeTask() throws(SwiftNetworkingError) -> URLSessionWebSocketTask {

        if case let .failure(error) = request {
            throw error
        }

        guard let task = underlying.withLock({ $0 }) else {
            throw .invalidRequest("the websocket has not been opened")
        }

        return task
    }

    private func transition(to newStatus: NetworkTaskStatus) {

        statusLock.withLock { current in
            switch current {
            case .cancelled, .completed, .failed:
                return
            default:
                current = newStatus
            }
        }
    }
}

// MARK: - Ping state
private extension URLSessionWebSocketNetworkTask {

    struct PingState {

        // MARK: Properties
        var continuation: CheckedContinuation<Result<Void, SwiftNetworkingError>, Never>?
        var cancelled: Bool = false
    }
}

// MARK: - Task delegate
private extension URLSessionWebSocketNetworkTask {

    final class TaskDelegate: NSObject, URLSessionWebSocketDelegate, @unchecked Sendable {

        // MARK: Properties
        let isClosing: Mutex<Bool> = Mutex(false)

        private let events: AsyncStream<WebSocketTaskEvent>.Continuation
        private let pinning: CertificatePinning?

        // MARK: Initializer
        init(
            _ events: AsyncStream<WebSocketTaskEvent>.Continuation,
            pinning: CertificatePinning?
        ) {
            self.events = events
            self.pinning = pinning
        }

        // MARK: Functions
        func urlSession(
            _ session: URLSession,
            task: URLSessionTask,
            didReceive challenge: URLAuthenticationChallenge,
            completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
        ) {
            let (disposition, credential) = resolvePinning(
                challenge,
                pinning: pinning
            )
            completionHandler(
                disposition,
                credential
            )
        }

        func urlSession(
            _ session: URLSession,
            webSocketTask: URLSessionWebSocketTask,
            didOpenWithProtocol protocol: String?
        ) {
            events.yield(.opened(protocol: `protocol`))
        }

        func urlSession(
            _ session: URLSession,
            webSocketTask: URLSessionWebSocketTask,
            didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
            reason: Data?
        ) {
            isClosing.withLock { $0 = true }
            events.yield(.closed(WebSocketCloseCode(closeCode), reason: reason))
            events.finish()
        }
    }
}

// MARK: - Message bridging
private extension WebSocketMessage {

    var urlSessionMessage: URLSessionWebSocketTask.Message {

        switch self {
        case let .text(text):
            .string(text)
        case let .data(data):
            .data(data)
        }
    }

    init(_ message: URLSessionWebSocketTask.Message) throws(SwiftNetworkingError) {

        switch message {
        case let .string(text):
            self = .text(text)
        case let .data(data):
            self = .data(data)
        @unknown default:
            throw .invalidRequest("unsupported websocket message frame")
        }
    }
}

// MARK: - Close code bridging
private extension WebSocketCloseCode {

    var urlSessionCloseCode: URLSessionWebSocketTask.CloseCode {

        switch self {
        case .normalClosure:
            .normalClosure
        case .goingAway:
            .goingAway
        case .protocolError:
            .protocolError
        case .unsupportedData:
            .unsupportedData
        case .noStatusReceived:
            .noStatusReceived
        case .abnormalClosure:
            .abnormalClosure
        case .invalidFramePayloadData:
            .invalidFramePayloadData
        case .policyViolation:
            .policyViolation
        case .messageTooBig:
            .messageTooBig
        case .mandatoryExtensionMissing:
            .mandatoryExtensionMissing
        case .internalServerError:
            .internalServerError
        case .tlsHandshakeFailure:
            .tlsHandshakeFailure
        }
    }

    init(_ code: URLSessionWebSocketTask.CloseCode) {

        switch code {
        case .normalClosure:
            self = .normalClosure
        case .goingAway:
            self = .goingAway
        case .protocolError:
            self = .protocolError
        case .unsupportedData:
            self = .unsupportedData
        case .noStatusReceived:
            self = .noStatusReceived
        case .abnormalClosure:
            self = .abnormalClosure
        case .invalidFramePayloadData:
            self = .invalidFramePayloadData
        case .policyViolation:
            self = .policyViolation
        case .messageTooBig:
            self = .messageTooBig
        case .mandatoryExtensionMissing:
            self = .mandatoryExtensionMissing
        case .internalServerError:
            self = .internalServerError
        case .tlsHandshakeFailure:
            self = .tlsHandshakeFailure
        case .invalid:
            self = .abnormalClosure
        @unknown default:
            self = .abnormalClosure
        }
    }
}
