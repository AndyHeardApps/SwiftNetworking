import Foundation
import Synchronization

final class URLSessionDataNetworkTask: DataNetworkTask {

    // MARK: - Properties
    private let core: URLSessionTaskCore<Data>

    var progress: AsyncStream<TransferProgress> {
        core.progress
    }
    var status: AsyncStream<NetworkTaskStatus> {
        core.status
    }

    var currentStatus: NetworkTaskStatus {
        core.currentStatus
    }

    // MARK: - Initializer
    init(
        urlRequest: Result<URLRequest, SwiftNetworkingError>,
        session: URLSession,
        resourceTimeout: Duration? = nil,
        redirectPolicy: RedirectPolicy? = nil,
        pinning: CertificatePinning? = nil
    ) {

        self.core = URLSessionTaskCore(resourceTimeout: resourceTimeout) { progressContinuation in
            let delegate = TaskDelegate(
                progressContinuation,
                redirectPolicy: redirectPolicy,
                pinning: pinning
            )
            return .init(
                perform: { () async throws(SwiftNetworkingError) -> Response<Data> in
                    let urlRequest = try urlRequest.get()
                    let data: Data
                    let urlResponse: URLResponse

                    do {
                        let (bytes, response) = try await session.bytes(
                            for: urlRequest,
                            delegate: delegate
                        )
                        urlResponse = response
                        let expected = response.expectedContentLength
                        var accumulated = Data(capacity: max(Int(expected), 0))
                        var lastEmitted = 0

                        for try await byte in bytes {
                            accumulated.append(byte)

                            if accumulated.count - lastEmitted >= 16_384 {
                                lastEmitted = accumulated.count
                                progressContinuation.yield(
                                    TransferProgress(
                                        bytesReceived: Int64(accumulated.count),
                                        totalBytesExpected: max(expected, 0)
                                    )
                                )
                            }
                        }

                        progressContinuation.yield(
                            TransferProgress(
                                bytesReceived: Int64(accumulated.count),
                                totalBytesExpected: max(expected, 0)
                            )
                        )
                        data = accumulated
                    } catch {
                        throw .transport(error)
                    }

                    let (statusCode, headers) = mapURLResponse(urlResponse)
                    return Response(
                        statusCode: statusCode,
                        headers: headers,
                        content: data
                    )
                },
                onCancel: { delegate.cancelUnderlying() }
            )
        }
    }

    // MARK: - NetworkTask
    func resume() {
        core.resume()
    }

    func cancel() {
        core.cancel()
    }

    // MARK: - DataNetworkTask
    func response() async throws(SwiftNetworkingError) -> Response<Data> {
        try await core.response()
    }
}

// MARK: - Task delegate
private extension URLSessionDataNetworkTask {

    final class TaskDelegate: NSObject, URLSessionTaskDelegate, @unchecked Sendable {

        // MARK: Properties
        private let progress: AsyncStream<TransferProgress>.Continuation
        private let redirectPolicy: RedirectPolicy?
        private let pinning: CertificatePinning?
        private let underlying: Mutex<URLSessionTask?> = Mutex(nil)

        // MARK: Initializer
        init(
            _ progress: AsyncStream<TransferProgress>.Continuation,
            redirectPolicy: RedirectPolicy?,
            pinning: CertificatePinning?
        ) {

            self.progress = progress
            self.redirectPolicy = redirectPolicy
            self.pinning = pinning
        }

        // MARK: Functions
        func cancelUnderlying() {

            underlying
                .withLock { $0 }?
                .cancel()
        }

        func urlSession(
            _ session: URLSession,
            didCreateTask task: URLSessionTask
        ) {
            underlying.withLock { $0 = task }
        }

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
            task: URLSessionTask,
            willPerformHTTPRedirection response: HTTPURLResponse,
            newRequest request: URLRequest,
            completionHandler: @escaping (URLRequest?) -> Void
        ) {

            completionHandler(
                resolveRedirect(
                    policy: redirectPolicy,
                    response: response,
                    newRequest: request,
                    originalRequest: task.originalRequest
                )
            )
        }

        func urlSession(
            _ session: URLSession,
            task: URLSessionTask,
            didSendBodyData bytesSent: Int64,
            totalBytesSent: Int64,
            totalBytesExpectedToSend: Int64
        ) {

            progress.yield(
                TransferProgress(
                    bytesSent: totalBytesSent,
                    totalBytesToSend: max(totalBytesExpectedToSend, 0)
                )
            )
        }
    }
}
