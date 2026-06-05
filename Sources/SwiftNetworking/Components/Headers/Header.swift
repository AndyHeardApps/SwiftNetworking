
extension Headers {

    /// A single HTTP header field — one key with one or more values.
    ///
    /// Multiple values for the same key are stored in ``values`` and serialised as a
    /// comma-joined list, as required by RFC 9110. Use ``Headers`` to manage a full
    /// collection of fields.
    ///
    /// ```swift
    /// let header = Headers.Header(key: .accept, value: "application/json")
    /// ```
    ///
    /// - SeeAlso: ``Headers``, ``Headers/Key``
    public struct Header: Hashable, Sendable {

        // MARK: - Properties

        /// The header field name.
        public let key: Key

        /// The field values. Multiple values are joined with `", "` when serialised.
        public let values: [String]

        // MARK: - Initializers

        /// Creates a header field with multiple values.
        ///
        /// - Parameters:
        ///   - key: The header field name.
        ///   - values: The field values.
        public init(
            key: Key,
            values: [String]
        ) {
            self.key = key
            self.values = values
        }

        /// Creates a header field with a single value.
        ///
        /// - Parameters:
        ///   - key: The header field name.
        ///   - value: The field value.
        public init(
            key: Key,
            value: String
        ) {
            self.key = key
            self.values = [value]
        }

        init(_ key: Key) {
            self.key = key
            self.values = []
        }
    }
}

// MARK: - Header management
extension Headers.Header {

    mutating func append(_ newValue: String) {

        self = Self(
            key: key,
            values: values + [newValue]
        )
    }
}

// MARK: - Custom string convertible
extension Headers.Header: CustomStringConvertible {

    /// The header field serialised as `"Key: value1, value2"`.
    public var description: String {
        "\(key.rawValue): \(values.joined(separator: ", "))"
    }
}

// MARK: - Header representable
extension Headers.Header: HeaderRepresentable {

    /// Wraps the header in a single-element collection to satisfy ``HeaderRepresentable``.
    public var headers: CollectionOfOne<Headers.Header> {
        CollectionOfOne(self)
    }
}
