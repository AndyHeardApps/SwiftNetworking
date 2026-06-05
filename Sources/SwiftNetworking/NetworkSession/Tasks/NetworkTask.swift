import Foundation

/// The base protocol for all observable network tasks.
///
/// `NetworkTask` provides lifecycle control and async streams for monitoring progress and
/// status changes. Concrete protocols — ``DataNetworkTask``, ``UploadNetworkTask``, and
/// ``DownloadNetworkTask`` — refine this with a typed `response()` method.
///
/// - SeeAlso: ``DataNetworkTask``, ``UploadNetworkTask``, ``DownloadNetworkTask``,
///   ``TransferProgress``, ``NetworkTaskStatus``
public protocol NetworkTask: Sendable {

    // MARK: - Functions

    /// Starts or resumes the task.
    func resume()

    /// Cancels the task.
    func cancel()

    // MARK: - Properties

    /// An async stream of byte-transfer progress events.
    var progress: AsyncStream<TransferProgress> { get }

    /// An async stream of task lifecycle status changes.
    var status: AsyncStream<NetworkTaskStatus> { get }

    /// The most recent lifecycle status of this task.
    var currentStatus: NetworkTaskStatus { get }
}
