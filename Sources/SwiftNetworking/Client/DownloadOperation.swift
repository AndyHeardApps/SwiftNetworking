import Foundation

/// An in-flight download with observable progress streams, cancellation, and resume-data support.
///
/// Created by ``Client/downloadTask(_:to:)``; you do not construct this directly. The download
/// starts immediately. Await ``value`` for the result, or iterate ``progress`` for live feedback:
///
/// ```swift
/// let operation = client.downloadTask(videoRequest, to: destinationURL)
///
/// Task {
///     for await progress in operation.progress {
///         await MainActor.run { downloadBar.fractionCompleted = progress.fractionCompleted }
///     }
/// }
///
/// let response = try await operation.value
/// ```
///
/// To support pause/resume, call ``cancelProducingResumeData()`` and pass the returned data
/// back to the session when restarting.
///
/// - SeeAlso: ``NetworkOperation``, ``Client/downloadTask(_:to:)``
public struct DownloadOperation {

    // MARK: - Properties

    /// An async stream of transfer-progress events for this download.
    public let progress: AsyncStream<TransferProgress>

    /// An async stream of task-lifecycle status events for this download.
    public let status: AsyncStream<NetworkTaskStatus>

    private let work: Task<Result<Response<URL>, SwiftNetworkingError>, Never>
    private let monitor: TransferMonitor

    // MARK: - Initializer
    init(
        progress: AsyncStream<TransferProgress>,
        status: AsyncStream<NetworkTaskStatus>,
        work: Task<Result<Response<URL>, SwiftNetworkingError>, Never>,
        monitor: TransferMonitor
    ) {

        self.progress = progress
        self.status = status
        self.work = work
        self.monitor = monitor
    }

    // MARK: - Awaiting

    /// Awaits the completed download response.
    ///
    /// - Throws: ``SwiftNetworkingError`` on network failure or if the destination move fails.
    public var value: Response<URL> {

        get async throws(SwiftNetworkingError) {
            try await work.value.get()
        }
    }

    // MARK: - Cancelling

    /// Cancels the in-flight download.
    ///
    /// The ``progress`` and ``status`` streams finish after cancellation.
    public func cancel() {
        monitor.cancel()
        work.cancel()
    }

    /// Cancels the download and returns resume data if the session supports it.
    ///
    /// Pass the returned data to the session's resume API to continue the download from
    /// where it left off. Returns `nil` if the download cannot be resumed.
    ///
    /// - Returns: Resume data for restarting the download, or `nil`.
    @discardableResult
    public func cancelProducingResumeData() async -> Data? {

        let resumeData = await monitor.cancelProducingResumeData()
        work.cancel()
        return resumeData
    }
}
