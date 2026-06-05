import Foundation

/// A task that manages a WebSocket connection's full-duplex message exchange.
///
/// Created by ``NetworkSession/webSocketTask(for:)``; you do not construct this directly.
/// Use the higher-level ``WebSocketConnection`` API rather than calling these methods directly.
///
/// - SeeAlso: ``WebSocketConnection``, ``NetworkSession``
public protocol WebSocketNetworkTask: Sendable {

    // MARK: - Lifecycle

    /// Opens the WebSocket connection.
    func resume()

    /// Closes the connection with the given close code and optional reason data.
    func close(
        with code: WebSocketCloseCode,
        reason: Data?
    )

    // MARK: - Messaging

    /// Sends a message over the WebSocket connection.
    ///
    /// - Parameter message: The message to send.
    /// - Throws: ``SwiftNetworkingError`` if the send fails.
    func send(_ message: WebSocketMessage) async throws(SwiftNetworkingError)

    /// Awaits the next incoming message.
    ///
    /// - Returns: The received message.
    /// - Throws: ``SwiftNetworkingError`` if the connection closes or fails.
    func receive() async throws(SwiftNetworkingError) -> WebSocketMessage

    /// Sends a ping and awaits the pong.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the ping fails.
    func sendPing() async throws(SwiftNetworkingError)

    // MARK: - Observation

    /// An async stream of WebSocket lifecycle and message events.
    var events: AsyncStream<WebSocketTaskEvent> { get }

    /// The most recent lifecycle status of this task.
    var currentStatus: NetworkTaskStatus { get }
}
