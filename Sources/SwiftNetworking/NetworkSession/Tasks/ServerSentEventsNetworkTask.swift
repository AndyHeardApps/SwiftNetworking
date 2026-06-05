import Foundation

/// A task that manages a Server-Sent Events (SSE) connection and streams incoming events.
///
/// Created by ``NetworkSession/serverSentEventsTask(for:)``; you do not construct this directly.
/// Use the higher-level ``ServerSentEventsConnection`` API rather than calling these methods directly.
///
/// - SeeAlso: ``NetworkSession``
public protocol ServerSentEventsNetworkTask: Sendable {

    // MARK: - Lifecycle

    /// Opens the SSE connection and starts receiving events.
    func resume()

    /// Cancels the SSE connection.
    func cancel()

    // MARK: - Observation

    /// An async stream of raw SSE task events (data frames and status changes).
    var events: AsyncStream<ServerSentEventsTaskEvent> { get }

    /// The most recent lifecycle status of this task.
    var currentStatus: NetworkTaskStatus { get }
}
