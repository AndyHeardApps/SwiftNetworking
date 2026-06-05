import Foundation

/// A type that can be decoded from a raw ``WebSocketMessage``.
///
/// Conform to `WebSocketIncomingMessage` to receive typed values from a ``WebSocketConnection``.
/// `String` and ``WebSocketMessage`` itself already conform — provide a custom conformance
/// when the message carries structured data:
///
/// ```swift
/// struct ChatEvent: WebSocketIncomingMessage, Decodable {
///     let sender: String
///     let text: String
///
///     init(_ message: WebSocketMessage) throws(SwiftNetworkingError) {
///         self = try message.decoded(ChatEvent.self)
///     }
/// }
/// ```
///
/// - SeeAlso: ``WebSocketConnection``, ``WebSocketMessage``
public protocol WebSocketIncomingMessage: Sendable {

    // MARK: - Initializer

    /// Decodes a typed message from the raw ``WebSocketMessage`` frame.
    ///
    /// - Parameter message: The raw frame received from the connection.
    /// - Throws: ``SwiftNetworkingError`` if the frame cannot be decoded into this type.
    init(_ message: WebSocketMessage) throws(SwiftNetworkingError)
}

// MARK: - Raw message passthrough
extension WebSocketMessage: WebSocketIncomingMessage {

    public init(_ message: WebSocketMessage) throws(SwiftNetworkingError) {
        self = message
    }
}

// MARK: - String conformance
extension String: WebSocketIncomingMessage {

    public init(_ message: WebSocketMessage) throws(SwiftNetworkingError) {

        switch message {
        case let .text(text):
            self = text
        case let .data(data):
            guard let text = String(
                data: data,
                encoding: .utf8
            ) else {
                throw .decoding(.invalidStringEncoding(.utf8))
            }

            self = text
        }
    }
}

// MARK: - JSON helper
extension WebSocketMessage {

    /// Decodes the message payload as the given `Decodable` type using JSON.
    ///
    /// Works for both `.text` and `.data` frames — text is UTF-8 encoded before decoding.
    ///
    /// - Parameters:
    ///   - type: The expected decoded type.
    ///   - decoder: The JSON decoder to use. Defaults to a fresh `JSONDecoder()`.
    /// - Returns: The decoded value.
    /// - Throws: ``SwiftNetworkingError`` if decoding fails.
    public func decoded<Value: Decodable>(
        _ type: Value.Type,
        decoder: JSONDecoder = JSONDecoder()
    ) throws(SwiftNetworkingError) -> Value {

        let data: Data

        switch self {
        case let .text(text):
            guard let encoded = text.data(using: .utf8) else {
                throw .decoding(.invalidStringEncoding(.utf8))
            }

            data = encoded
        case let .data(payload):
            data = payload
        }

        do {
            return try decoder.decode(
                Value.self,
                from: data
            )
        } catch let error as Swift.DecodingError {
            throw .decoding(.swiftDecodingError(error))
        } catch {
            throw .unknown(error)
        }
    }
}
