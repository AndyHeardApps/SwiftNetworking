import Foundation

/// A type that can be encoded into a raw ``WebSocketMessage`` for sending.
///
/// Conform to `WebSocketOutgoingMessage` to send typed values through a ``WebSocketConnection``.
/// `String` and ``WebSocketMessage`` itself already conform — provide a custom conformance
/// to send structured data:
///
/// ```swift
/// struct ChatMessage: WebSocketOutgoingMessage, Encodable {
///     let text: String
///
///     func encode() throws(SwiftNetworkingError) -> WebSocketMessage {
///         try .json(self)
///     }
/// }
/// ```
///
/// - SeeAlso: ``WebSocketConnection``, ``WebSocketMessage``
public protocol WebSocketOutgoingMessage: Sendable {

    // MARK: - Encoding

    /// Encodes this value into a raw ``WebSocketMessage`` frame.
    ///
    /// - Returns: A `.text` or `.data` frame to send over the connection.
    /// - Throws: ``SwiftNetworkingError`` if encoding fails.
    func encode() throws(SwiftNetworkingError) -> WebSocketMessage
}

// MARK: - Raw message passthrough
extension WebSocketMessage: WebSocketOutgoingMessage {

    public func encode() throws(SwiftNetworkingError) -> WebSocketMessage {
        self
    }
}

// MARK: - String conformance
extension String: WebSocketOutgoingMessage {

    public func encode() throws(SwiftNetworkingError) -> WebSocketMessage {
        .text(self)
    }
}

// MARK: - JSON helper
extension WebSocketMessage {

    /// Encodes a value as JSON and wraps it in a ``WebSocketMessage``.
    ///
    /// JSON over WebSocket is conventionally exchanged as text frames, and many servers reject
    /// binary frames, so the payload is sent as `.text` by default. Pass `as: .binary` to send the
    /// encoded JSON bytes as a `.data` frame instead.
    ///
    /// - Parameters:
    ///   - value: The `Encodable` value to encode.
    ///   - frame: The wire frame type to use. Defaults to `.text`.
    ///   - encoder: The JSON encoder to use. Defaults to a fresh `JSONEncoder()`.
    /// - Returns: A `.text` or `.data` message containing the JSON-encoded payload.
    /// - Throws: ``SwiftNetworkingError`` if encoding fails.
    public static func json(
        _ value: some Encodable,
        as frame: Frame = .text,
        encoder: JSONEncoder = JSONEncoder()
    ) throws(SwiftNetworkingError) -> WebSocketMessage {

        let data: Data

        do {
            data = try encoder.encode(value)
        } catch let error as Swift.EncodingError {
            throw .encoding(.swiftEncodingError(error))
        } catch {
            throw .unknown(error)
        }

        switch frame {
        case .binary:
            return .data(data)
        case .text:
            guard let text = String(data: data, encoding: .utf8) else {
                throw .encoding(.invalidJSONObject("the encoded JSON payload is not valid UTF-8"))
            }

            return .text(text)
        }
    }
}
