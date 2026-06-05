import Foundation
import Synchronization

final class URLSessionDownloadNetworkTask: DownloadNetworkTask {

    // MARK: - Properties
    private let core: URLSessionTaskCore<URL>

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
        source: Source,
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
                perform: { () async throws(SwiftNetworkingError) -> Response<URL> in
                    let temporaryURL: URL
                    let urlResponse: URLResponse

                    do {
                        switch source {
                        case let .request(urlRequestResult):
                            let urlRequest = try urlRequestResult.get()
                            (temporaryURL, urlResponse) = try await session.download(
                                for: urlRequest,
                                delegate: delegate
                            )
                        case let .resume(resumeData):
                            (temporaryURL, urlResponse) = try await session.download(
                                resumeFrom: resumeData,
                                delegate: delegate
                            )
                        }
                    } catch let error as SwiftNetworkingError {
                        throw error
                    } catch {
                        throw .transport(error)
                    }

                    let fileURL: URL

                    do {
                        fileURL = try Self.moveToCaches(temporaryURL)
                    } catch {
                        throw .io(error)
                    }

                    progressContinuation.yield(
                        TransferProgress(
                            bytesReceived: Self.fileSize(at: fileURL),
                            totalBytesExpected: max(urlResponse.expectedContentLength, 0)
                        )
                    )
                    let (statusCode, headers) = mapURLResponse(urlResponse)
                    return Response(
                        statusCode: statusCode,
                        headers: headers,
                        content: fileURL
                    )
                },
                onCancel: { delegate.cancelUnderlying() },
                produceResumeData: { await delegate.cancelProducingResumeData() }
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

    // MARK: - DownloadNetworkTask
    func response() async throws(SwiftNetworkingError) -> Response<URL> {
        try await core.response()
    }

    func cancelProducingResumeData() async -> Data? {
        await core.cancelProducingResumeData()
    }
}

// MARK: - Source
extension URLSessionDownloadNetworkTask {

    enum Source {

        // MARK: Cases
        case request(Result<URLRequest, SwiftNetworkingError>)
        case resume(Data)
    }
}

// MARK: - Task delegate
private extension URLSessionDownloadNetworkTask {

    final class TaskDelegate: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {

        // MARK: Properties
        private let progress: AsyncStream<TransferProgress>.Continuation
        private let redirectPolicy: RedirectPolicy?
        private let pinning: CertificatePinning?
        private let underlying: Mutex<URLSessionDownloadTask?> = Mutex(nil)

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

        func cancelProducingResumeData() async -> Data? {

            guard let task = underlying.withLock({ $0 }) else {
                return nil
            }

            return await withCheckedContinuation { continuation in
                task.cancel(byProducingResumeData: { resumeData in
                    continuation.resume(returning: resumeData)
                })
            }
        }

        func urlSession(
            _ session: URLSession,
            downloadTask: URLSessionDownloadTask,
            didWriteData bytesWritten: Int64,
            totalBytesWritten: Int64,
            totalBytesExpectedToWrite: Int64
        ) {

            underlying.withLock { $0 = downloadTask }
            progress.yield(
                TransferProgress(
                    bytesReceived: totalBytesWritten,
                    totalBytesExpected: max(totalBytesExpectedToWrite, 0)
                )
            )
        }

        func urlSession(
            _ session: URLSession,
            downloadTask: URLSessionDownloadTask,
            didFinishDownloadingTo location: URL
        ) {
            underlying.withLock { $0 = downloadTask }
        }
    }
}

// MARK: - File relocation
extension URLSessionDownloadNetworkTask {

    private static func moveToCaches(_ temporaryURL: URL) throws -> URL {

        let cachesDirectory = try FileManager.default.url(
            for: .cachesDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let destination = cachesDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.moveItem(
            at: temporaryURL,
            to: destination
        )
        return destination
    }

    private static func fileSize(at url: URL) -> Int64 {
        let values = try? url.resourceValues(forKeys: [.fileSizeKey])
        return Int64(values?.fileSize ?? 0)
    }
}
