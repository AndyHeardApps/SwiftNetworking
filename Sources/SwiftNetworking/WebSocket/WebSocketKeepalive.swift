import Foundation

/// Configuration for automatic WebSocket keepalive pings.
///
/// Pass a `WebSocketKeepalive` to ``SessionClient/webSocket(_:sending:receiving:keepalive:)``
/// to have the connection ping the server on a regular interval and close automatically if
/// the server stops responding:
///
/// ```swift
/// let connection = try await client.webSocket(
///     ChatRequest(),
///     sending: ChatMessage.self,
///     receiving: ChatEvent.self,
///     keepalive: WebSocketKeepalive(interval: .seconds(30))
/// )
/// ```
///
/// If a ping sent at ``interval`` receives no pong within ``timeout``, the connection is
/// closed with ``closeCode``.
///
/// - SeeAlso: ``WebSocketConnection``
public struct WebSocketKeepalive: Sendable, Hashable {

    // MARK: - Properties

    /// How often to send a ping to the server.
    public let interval: Duration

    /// How long to wait for a pong before declaring the connection dead. Defaults to 10 s.
    public let timeout: Duration

    /// The close code sent when a ping times out. Defaults to `.goingAway`.
    public let closeCode: WebSocketCloseCode

    // MARK: - Initializer

    /// Creates a keepalive configuration.
    ///
    /// - Parameters:
    ///   - interval: How often to ping the server.
    ///   - timeout: Maximum time to wait for a pong before closing. Defaults to 10 s.
    ///   - closeCode: The close code sent on ping timeout. Defaults to `.goingAway`.
    public init(
        interval: Duration,
        timeout: Duration = .seconds(10),
        closeCode: WebSocketCloseCode = .goingAway
    ) {

        self.interval = interval
        self.timeout = timeout
        self.closeCode = closeCode
    }
}
