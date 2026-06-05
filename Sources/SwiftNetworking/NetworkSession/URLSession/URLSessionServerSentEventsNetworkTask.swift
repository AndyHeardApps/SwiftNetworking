import Foundation
import Synchronization

final class URLSessionServerSentEventsNetworkTask: ServerSentEventsNetworkTask {

    // MARK: - Properties
    private let request: Result<URLRequest, SwiftNetworkingError>
    private let session: URLSession
    private let delegate: TaskDelegate

    private let underlying: Mutex<URLSessionTask?> = Mutex(nil)
    private let statusLock: Mutex<NetworkTaskStatus> = Mutex(.created)
    private let driver: Mutex<Task<Void, Never>?> = Mutex(nil)
    private let eventsContinuation: AsyncStream<ServerSentEventsTaskEvent>.Continuation

    let events: AsyncStream<ServerSentEventsTaskEvent>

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
        self.delegate = TaskDelegate(pinning: pinning)
    }

    // MARK: - Lifecycle
    func resume() {

        let urlRequest: URLRequest

        switch request {
        case let .success(value):
            urlRequest = value
        case let .failure(error):
            transition(to: .failed)
            eventsContinuation.yield(.failed(error))
            eventsContinuation.finish()
            return
        }

        transition(to: .running)

        let work = Task { [session, delegate, eventsContinuation, weak self] in

            do {
                let (bytes, _) = try await session.bytes(
                    for: urlRequest,
                    delegate: delegate
                )
                self?.underlying.withLock { $0 = bytes.task }
                try await Self.readLines(from: bytes, into: eventsContinuation)
                self?.transition(to: .completed)
                eventsContinuation.yield(.completed)
            } catch {
                self?.transition(to: .failed)
                eventsContinuation.yield(.failed(.transport(error)))
            }

            eventsContinuation.finish()
        }

        driver.withLock { $0 = work }
    }

    func cancel() {

        driver.withLock { $0 }?.cancel()
        underlying.withLock { $0 }?.cancel()
        transition(to: .cancelled)
        eventsContinuation.finish()
    }

    // MARK: - Helpers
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

// MARK: - Line reading
private extension URLSessionServerSentEventsNetworkTask {

    static func readLines(
        from bytes: URLSession.AsyncBytes,
        into continuation: AsyncStream<ServerSentEventsTaskEvent>.Continuation
    ) async throws {

        var lineBuffer: [UInt8] = []

        for try await byte in bytes {
            if byte == UInt8(ascii: "\n") {
                if lineBuffer.last == UInt8(ascii: "\r") {
                    lineBuffer.removeLast()
                }
                continuation.yield(.line(String(decoding: lineBuffer, as: UTF8.self)))
                lineBuffer.removeAll(keepingCapacity: true)
            } else {
                lineBuffer.append(byte)
            }
        }

        if !lineBuffer.isEmpty {
            continuation.yield(.line(String(decoding: lineBuffer, as: UTF8.self)))
        }
    }
}

// MARK: - Task delegate
private extension URLSessionServerSentEventsNetworkTask {

    final class TaskDelegate: NSObject, URLSessionTaskDelegate, @unchecked Sendable {

        // MARK: Properties
        private let pinning: CertificatePinning?

        // MARK: Initializer
        init(pinning: CertificatePinning?) {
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
    }
}
