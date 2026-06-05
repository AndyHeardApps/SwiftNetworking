import Foundation

/// A lifecycle event emitted by a ``WebSocketNetworkTask``.
///
/// Observe these via ``WebSocketNetworkTask/events`` or ``WebSocketConnection/events``
/// to track when the handshake completes and when the connection closes.
///
/// - SeeAlso: ``WebSocketNetworkTask``, ``WebSocketConnection``
public enum WebSocketTaskEvent: Sendable, Hashable {

    // MARK: - Cases

    /// The WebSocket handshake completed and the connection is open.
    ///
    /// - Parameter protocol: The negotiated sub-protocol string, if the server selected one.
    case opened(protocol: String?)

    /// The connection closed.
    ///
    /// - Parameters:
    ///   - code: The close code from the close frame.
    ///   - reason: Optional reason data included in the close frame.
    case closed(WebSocketCloseCode, reason: Data?)
}
