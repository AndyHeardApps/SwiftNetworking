import Foundation

/// A WebSocket message payload — either a UTF-8 text frame or raw binary data.
///
/// Received via ``WebSocketNetworkTask/receive()`` or the ``WebSocketConnection/messages``
/// stream. Use ``decoded(_:decoder:)`` to extract a typed value from the payload:
///
/// ```swift
/// let message: WebSocketMessage = try await task.receive()
/// let event = try message.decoded(ChatEvent.self)
/// ```
///
/// - SeeAlso: ``WebSocketNetworkTask``, ``WebSocketConnection``
public enum WebSocketMessage: Sendable, Hashable {

    // MARK: - Cases

    /// A UTF-8 text frame.
    case text(String)

    /// A binary data frame.
    case data(Data)
}

// MARK: - Frame
extension WebSocketMessage {

    /// The wire frame type used when encoding a value into a ``WebSocketMessage``.
    public enum Frame: Sendable {

        // MARK: - Cases

        /// A UTF-8 text frame.
        case text

        /// A binary data frame.
        case binary
    }
}

// MARK: - Custom string convertible
extension WebSocketMessage: CustomStringConvertible {

    public var description: String {

        switch self {
        case let .text(text):
            "text(\(text))"
        case let .data(data):
            "data(\(data.count) bytes)"
        }
    }
}
