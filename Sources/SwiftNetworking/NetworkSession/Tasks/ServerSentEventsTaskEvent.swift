import Foundation

/// A raw event emitted by a ``ServerSentEventsNetworkTask``.
///
/// These low-level events drive ``ServerSentEventsConnection``. Prefer consuming
/// ``ServerSentEventsConnection/events`` directly rather than handling these yourself.
///
/// - SeeAlso: ``ServerSentEventsNetworkTask``, ``ServerSentEventsConnection``
public enum ServerSentEventsTaskEvent: Sendable {

    // MARK: - Cases

    /// A raw line of text received from the server.
    case line(String)

    /// The server closed the connection normally.
    case completed

    /// The connection failed with an error.
    case failed(SwiftNetworkingError)
}
