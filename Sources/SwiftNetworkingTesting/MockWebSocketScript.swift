import Foundation
import SwiftNetworking

/// A pre-recorded sequence of incoming WebSocket messages for use with ``MockNetworkSession``.
///
/// Build a script using the static factory methods, optionally chaining `.failing(with:)` or
/// `.droppingPongs()`, then register it with ``MockNetworkSession/stubWebSocket(_:_:)``.
///
/// ```swift
/// session.stubWebSocket(.any, .text("hello", "world").droppingPongs())
/// ```
public struct MockWebSocketScript: Sendable {

    // MARK: - Properties

    /// The ordered sequence of incoming messages the mock task will deliver.
    public let incoming: [Result<WebSocketMessage, SwiftNetworkingError>]

    /// When `true`, the task never acknowledges pings — simulating a keepalive timeout.
    public let dropPongs: Bool

    // MARK: - Initializer

    /// Creates a script with the given incoming message sequence.
    ///
    /// - Parameters:
    ///   - incoming: The ordered messages to deliver. Defaults to empty (no incoming messages).
    ///   - dropPongs: When `true`, pings are counted but never acknowledged. Defaults to `false`.
    public init(
        incoming: [Result<WebSocketMessage, SwiftNetworkingError>] = [],
        dropPongs: Bool = false
    ) {

        self.incoming = incoming
        self.dropPongs = dropPongs
    }
}

// MARK: - Builders
extension MockWebSocketScript {

    /// Returns a script that delivers the given messages in order.
    ///
    /// - Parameter messages: The `WebSocketMessage` values to queue as incoming messages.
    public static func messages(_ messages: [WebSocketMessage]) -> MockWebSocketScript {
        MockWebSocketScript(incoming: messages.map { .success($0) })
    }

    /// Returns a script that delivers the given strings as `.text` messages in order.
    ///
    /// - Parameter strings: One or more string payloads to deliver as text frames.
    public static func text(_ strings: String...) -> MockWebSocketScript {
        messages(strings.map { .text($0) })
    }

    /// Returns a new script with the given error appended after all existing messages.
    ///
    /// The error is thrown from `receive()` after all queued messages have been consumed.
    ///
    /// - Parameter error: The error to inject.
    public func failing(with error: SwiftNetworkingError) -> MockWebSocketScript {
        MockWebSocketScript(
            incoming: incoming + [.failure(error)],
            dropPongs: dropPongs
        )
    }

    /// Returns a new script that never acknowledges pings.
    ///
    /// Use this to simulate a keepalive timeout in code that sends pings and waits for a pong.
    public func droppingPongs() -> MockWebSocketScript {
        MockWebSocketScript(
            incoming: incoming,
            dropPongs: true
        )
    }
}
