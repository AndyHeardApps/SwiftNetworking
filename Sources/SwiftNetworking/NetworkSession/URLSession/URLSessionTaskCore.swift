import Foundation
import Synchronization

final class URLSessionTaskCore<Content: Sendable>: Sendable {

    // MARK: - Properties
    let progress: AsyncStream<TransferProgress>
    let status: AsyncStream<NetworkTaskStatus>

    private let progressContinuation: AsyncStream<TransferProgress>.Continuation
    private let statusContinuation: AsyncStream<NetworkTaskStatus>.Continuation

    private let statusLock: Mutex<NetworkTaskStatus>
    private let workHandle: Mutex<Task<Result<Response<Content>, SwiftNetworkingError>, Never>?>

    private let handlers: Handlers
    private let resourceTimeout: Duration?

    var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(
        resourceTimeout: Duration? = nil,
        _ makeHandlers: (AsyncStream<TransferProgress>.Continuation) -> Handlers
    ) {

        let (progress, progressContinuation) = AsyncStream<TransferProgress>.makeStream()
        self.progress = progress
        self.progressContinuation = progressContinuation
        (self.status, self.statusContinuation) = AsyncStream.makeStream()
        self.statusLock = Mutex(.created)
        self.workHandle = Mutex(nil)
        self.handlers = makeHandlers(progressContinuation)
        self.resourceTimeout = resourceTimeout
        statusContinuation.yield(.created)
    }

    // MARK: - Types
    private typealias WorkTask = Task<Result<Response<Content>, SwiftNetworkingError>, Never>

    // MARK: - Lifecycle
    func resume() {
        startIfNeeded()
    }

    func response() async throws(SwiftNetworkingError) -> Response<Content> {

        let work = startIfNeeded()
        let result = await work.value
        return try result.get()
    }

    func cancel() {

        transition(to: .cancelled)
        handlers.onCancel()
        workHandle.withLock { $0 }?.cancel()
        progressContinuation.finish()
        statusContinuation.finish()
    }

    func cancelProducingResumeData() async -> Data? {

        transition(to: .cancelled)
        let resumeData: Data?

        if let produce = handlers.produceResumeData {
            resumeData = await produce()
        } else {
            resumeData = nil
        }

        workHandle.withLock { $0 }?.cancel()
        progressContinuation.finish()
        statusContinuation.finish()
        return resumeData
    }

    // MARK: - Work
    @discardableResult
    private func startIfNeeded() -> WorkTask {

        let perform = handlers.perform
        let onCancel = handlers.onCancel
        let resourceTimeout = resourceTimeout
        let progressContinuation = progressContinuation
        let statusContinuation = statusContinuation
        return workHandle.withLock { work in
            if let work {
                return work
            }

            let newWork: WorkTask = Task { [weak self] in
                guard let self else {
                    return .failure(.cancelled)
                }

                if self.currentStatus == .cancelled {
                    progressContinuation.finish()
                    statusContinuation.finish()
                    return .failure(.cancelled)
                }

                self.transition(to: .running)
                let result: Result<Response<Content>, SwiftNetworkingError>

                if let resourceTimeout {
                    result = await Self.run(
                        perform,
                        withDeadline: resourceTimeout,
                        onTimeout: onCancel
                    )
                } else {
                    do throws(SwiftNetworkingError) {
                        result = .success(try await perform())
                    } catch {
                        result = .failure(error)
                    }
                }

                switch result {
                case .success:
                    self.transition(to: .completed)
                case .failure:
                    self.transition(to: .failed)
                }

                progressContinuation.finish()
                statusContinuation.finish()
                return result
            }

            work = newWork
            return newWork
        }
    }

    private static func run(
        _ perform: @escaping @Sendable () async throws(SwiftNetworkingError) -> Response<Content>,
        withDeadline deadline: Duration,
        onTimeout: @escaping @Sendable () -> Void
    ) async -> Result<Response<Content>, SwiftNetworkingError> {

        await withTaskGroup(
            of: Result<Response<Content>, SwiftNetworkingError>?.self
        ) { group in
            group.addTask {
                do throws(SwiftNetworkingError) {
                    return .success(try await perform())
                } catch {
                    return .failure(error)
                }
            }

            group.addTask {
                try? await Task.sleep(for: deadline)

                if Task.isCancelled {
                    return nil
                }

                onTimeout()
                return .failure(.transport(URLError(.timedOut)))
            }

            for await value in group {
                if let value {
                    group.cancelAll()
                    return value
                }
            }

            return .failure(.transport(URLError(.timedOut)))
        }
    }

    private func transition(to newStatus: NetworkTaskStatus) {

        let didChange = statusLock.withLock { current -> Bool in
            switch current {
            case .cancelled, .completed, .failed:
                return false
            default:
                guard current != newStatus else {
                    return false
                }

                current = newStatus
                return true
            }
        }

        if didChange {
            statusContinuation.yield(newStatus)
        }
    }
}

// MARK: - Handlers
extension URLSessionTaskCore {

    struct Handlers {

        // MARK: Properties
        let perform: @Sendable () async throws(SwiftNetworkingError) -> Response<Content>
        let onCancel: @Sendable () -> Void
        var produceResumeData: (@Sendable () async -> Data?)?

        // MARK: Initializer
        init(
            perform: @escaping @Sendable () async throws(SwiftNetworkingError) -> Response<Content>,
            onCancel: @escaping @Sendable () -> Void,
            produceResumeData: (@Sendable () async -> Data?)? = nil
        ) {

            self.perform = perform
            self.onCancel = onCancel
            self.produceResumeData = produceResumeData
        }
    }
}

// MARK: - Redirect resolution
func resolveRedirect(
    policy: RedirectPolicy?,
    response: HTTPURLResponse,
    newRequest: URLRequest,
    originalRequest: URLRequest?
) -> URLRequest? {

    switch (policy ?? .follow).behavior {
    case .follow:
        return strippingCrossHostAuthorization(
            newRequest,
            originalRequest: originalRequest
        )
    case .dontFollow:
        return nil
    case let .custom(decide):
        let (statusCode, headers) = mapURLResponse(response)
        let mapped = Response<Void>(
            statusCode: statusCode,
            headers: headers,
            content: ()
        )

        guard
            let url = newRequest.url,
            decide(mapped, url)
        else {
            return nil
        }

        return newRequest
    }
}

// MARK: - Pinning resolution
func resolvePinning(
    _ challenge: URLAuthenticationChallenge,
    pinning: CertificatePinning?
) -> (URLSession.AuthChallengeDisposition, URLCredential?) {

    guard
        challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
        let pinning,
        let serverTrust = challenge.protectionSpace.serverTrust
    else {
        return (.performDefaultHandling, nil)
    }

    switch pinning.evaluate(serverTrust: serverTrust, host: challenge.protectionSpace.host) {
    case .accept:
        return (.useCredential, URLCredential(trust: serverTrust))
    case .reject:
        return (.cancelAuthenticationChallenge, nil)
    case .noPins:
        return (.performDefaultHandling, nil)
    }
}

private func strippingCrossHostAuthorization(
    _ newRequest: URLRequest,
    originalRequest: URLRequest?
) -> URLRequest {

    guard
        let originalHost = originalRequest?.url?.host,
        let newHost = newRequest.url?.host,
        originalHost != newHost
    else {
        return newRequest
    }

    var stripped = newRequest
    stripped.setValue(
        nil,
        forHTTPHeaderField: "Authorization"
    )
    return stripped
}

// MARK: - Response mapping
func mapURLResponse(_ response: URLResponse) -> (StatusCode, Headers) {

    guard case let http as HTTPURLResponse = response else {
        return (.unknown, Headers())
    }

    let statusCode = StatusCode(rawValue: http.statusCode) ?? .unknown
    let headers = Headers(
        http.allHeaderFields.map { key, value in
            Headers.Header(
                key: Headers.Key("\(key)"),
                values: ["\(value)"]
            )
        }
    )
    return (statusCode, headers)
}
