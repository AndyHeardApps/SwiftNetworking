import Foundation

/// A single event received from a Server-Sent Events stream.
///
/// Events arrive via ``ServerSentEventsConnection/events``. Use ``decoded(_:decoder:)``
/// to parse the `data` field as JSON:
///
/// ```swift
/// for try await event in connection.events {
///     let update: StockUpdate = try event.decoded(StockUpdate.self)
///     print(update)
/// }
/// ```
///
/// - SeeAlso: ``ServerSentEventsConnection``, ``SessionClient/serverSentEvents(_:)``
public struct ServerSentEvent: Hashable, Sendable {

    // MARK: - Properties

    /// The event ID from the `id:` field, if present.
    public let id: ID?

    /// The event type from the `event:` field. `nil` means the default `"message"` type.
    public let event: EventType?

    /// The payload from the `data:` field(s), joined with `\n` for multi-line events.
    public let data: String

    /// The reconnection interval from the `retry:` field, if the server specified one.
    public let retry: Duration?

    // MARK: - Initializer
    public init(
        id: ID? = nil,
        event: EventType? = nil,
        data: String,
        retry: Duration? = nil
    ) {

        self.id = id
        self.event = event
        self.data = data
        self.retry = retry
    }
}

// MARK: - ID
extension ServerSentEvent {

    /// A strongly typed event identifier from the SSE `id:` field.
    public struct ID: Hashable, Sendable {

        // MARK: - Properties

        /// The raw string value of the event ID.
        public let rawValue: String

        // MARK: - Initializer

        /// Creates an event ID from the given string.
        public init(_ rawValue: some StringProtocol) {
            self.rawValue = String(rawValue)
        }
    }
}

// MARK: - Expressible by string literal
extension ServerSentEvent.ID: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self.init(value)
    }
}

// MARK: - Custom string convertible
extension ServerSentEvent.ID: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

// MARK: - Event type
extension ServerSentEvent {

    /// A strongly typed event category from the SSE `event:` field.
    public struct EventType: Hashable, Sendable {

        // MARK: - Properties

        /// The raw string value of the event type.
        public let rawValue: String

        // MARK: - Initializer

        /// Creates an event type from the given string.
        public init(_ rawValue: some StringProtocol) {
            self.rawValue = String(rawValue)
        }

        // MARK: - Static properties

        /// The default `"message"` event type used when no `event:` field is present.
        public static var message: EventType {
            "message"
        }
    }
}

// MARK: - Expressible by string literal
extension ServerSentEvent.EventType: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self.init(value)
    }
}

// MARK: - Custom string convertible
extension ServerSentEvent.EventType: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

// MARK: - Decoding
extension ServerSentEvent {

    /// Decodes the ``data`` field as a JSON `Decodable` value.
    ///
    /// - Parameters:
    ///   - type: The expected decoded type. Can often be inferred from context.
    ///   - decoder: The JSON decoder to use. Defaults to a fresh `JSONDecoder()`.
    /// - Returns: The decoded value.
    /// - Throws: ``SwiftNetworkingError`` if the data is not valid JSON for the given type.
    public func decoded<Value: Decodable>(
        _ type: Value.Type = Value.self,
        decoder: JSONDecoder = JSONDecoder()
    ) throws(SwiftNetworkingError) -> Value {

        guard let payload = data.data(using: .utf8) else {
            throw .decoding(.invalidStringEncoding(.utf8))
        }

        do {
            return try decoder.decode(
                Value.self,
                from: payload
            )
        } catch let error as Swift.DecodingError {
            throw .decoding(.swiftDecodingError(error))
        } catch {
            throw .unknown(error)
        }
    }
}
