import Foundation

/// An in-flight network request with observable progress streams and cancellation support.
///
/// Created by ``Client/task(_:)``; you do not construct this directly. The underlying task
/// starts executing immediately. Await ``value`` to get the decoded response, or iterate
/// ``progress`` and ``status`` for live updates:
///
/// ```swift
/// let operation = client.task(
///     Endpoint()
///         .baseURL(#url("https://api.example.com"))
///         .path("large-export")
///         .decode(ExportData.self)
/// )
///
/// Task {
///     for await progress in operation.progress {
///         await MainActor.run { downloadProgress = progress.fractionCompleted }
///     }
/// }
///
/// let response = try await operation.value
/// ```
///
/// - SeeAlso: ``DownloadOperation``, ``Client/task(_:)``, ``TransferProgress``
public struct NetworkOperation<Output> {

    // MARK: - Properties

    /// An async stream of transfer-progress events for this request.
    public let progress: AsyncStream<TransferProgress>

    /// An async stream of task-lifecycle status events for this request.
    public let status: AsyncStream<NetworkTaskStatus>

    private let work: Task<Result<Response<Data>, SwiftNetworkingError>, Never>
    private let decode: (Response<Data>) throws(SwiftNetworkingError) -> Response<Output>
    private let monitor: TransferMonitor

    // MARK: - Initializer
    init(
        progress: AsyncStream<TransferProgress>,
        status: AsyncStream<NetworkTaskStatus>,
        work: Task<Result<Response<Data>, SwiftNetworkingError>, Never>,
        decode: @escaping (Response<Data>) throws(SwiftNetworkingError) -> Response<Output>,
        monitor: TransferMonitor
    ) {

        self.progress = progress
        self.status = status
        self.work = work
        self.decode = decode
        self.monitor = monitor
    }

    // MARK: - Awaiting

    /// Awaits the decoded response.
    ///
    /// Suspends until the request completes and the response decoder is applied.
    ///
    /// - Throws: ``SwiftNetworkingError`` on network failure or decoding failure.
    public var value: Response<Output> {

        get async throws(SwiftNetworkingError) {
            try decode(try await work.value.get())
        }
    }

    // MARK: - Cancelling

    /// Cancels the in-flight request.
    ///
    /// The ``progress`` and ``status`` streams will finish after cancellation.
    public func cancel() {
        monitor.cancel()
        work.cancel()
    }
}
