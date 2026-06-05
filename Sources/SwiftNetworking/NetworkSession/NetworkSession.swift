import Foundation

/// A transport abstraction that creates typed network tasks from a ``PreparedRequest``.
///
/// Implement this protocol to provide a custom transport layer — for example, a mock session
/// for testing, an HTTP/3 session, or one backed by a different networking library. The
/// standard implementation is ``URLSessionNetworkSession``.
///
/// Pass your session to ``SessionClient`` to build a client:
///
/// ```swift
/// let client = SessionClient(URLSessionNetworkSession())
/// ```
///
/// - SeeAlso: ``URLSessionNetworkSession``, ``SessionClient``
public protocol NetworkSession: Sendable {

    // MARK: - Associated types
    associatedtype DataTask: DataNetworkTask
    associatedtype UploadTask: UploadNetworkTask
    associatedtype DownloadTask: DownloadNetworkTask
    associatedtype WebSocketTask: WebSocketNetworkTask
    associatedtype ServerSentEventsTask: ServerSentEventsNetworkTask

    // MARK: - Tasks

    /// Creates a data task for the given request.
    func dataTask(for request: PreparedRequest) -> DataTask

    /// Creates an upload task for the given request and body.
    func uploadTask(
        for request: PreparedRequest,
        from body: UploadBody
    ) -> UploadTask

    /// Creates a download task for the given request.
    func downloadTask(for request: PreparedRequest) -> DownloadTask

    /// Creates a WebSocket task for the given request.
    func webSocketTask(for request: PreparedRequest) -> WebSocketTask

    /// Creates a Server-Sent Events task for the given request.
    func serverSentEventsTask(for request: PreparedRequest) -> ServerSentEventsTask
}
