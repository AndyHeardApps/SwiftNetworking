
extension Query {

    /// A single URL query parameter.
    ///
    /// A `Query.Item` can carry zero or more string values for the same key. Use
    /// ``flag(key:)`` for boolean flags that have no value (`?active`), and the typed
    /// static factories — ``string(key:value:)``, ``int(key:value:)``, etc. — for
    /// single values, or their multi-value variants for repeated keys.
    ///
    /// ```swift
    /// Endpoint()
    ///     .query {
    ///         Query.Item.int(key: "page", value: page)
    ///         Query.Item.int(key: "per_page", value: pageSize)
    ///         Query.Item.flag(key: "include_archived")
    ///     }
    /// ```
    ///
    /// - SeeAlso: ``Query``
    public struct Item: Hashable, Sendable {

        // MARK: - Properties

        /// The query parameter key.
        public let key: String

        /// The parameter values, or `nil` for a flag with no value.
        ///
        /// A `nil` value serialises as `?key` (no `=`). An empty array serialises
        /// as `?key=`. Multiple values produce repeated keys: `?key=a&key=b`.
        public let values: [String]?

        // MARK: - Initializer

        /// Creates a query item with a key and optional values.
        ///
        /// - Parameters:
        ///   - key: The query parameter key.
        ///   - values: The parameter values, or `nil` for a value-less flag.
        public init(
            key: some StringProtocol,
            values: [String]? = nil
        ) {
            self.key = String(key)
            self.values = values
        }

        init(_ key: String) {
            self.key = key
            self.values = nil
        }
    }
}

// MARK: - Expressible by string literal
extension Query.Item: ExpressibleByStringLiteral {

    /// Creates a query item by parsing a `"key=value"` string literal.
    ///
    /// - Parameter value: A `key=value` or bare `key` string.
    public init(stringLiteral value: String) {

        let components = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: "=")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if components.isEmpty {
            self.key = ""
            self.values = nil
        } else if components.count == 1 {
            self.key = components[0]
            self.values = nil
        } else {
            self.key = components[0]
            self.values = [components[1]]
        }
    }
}

// MARK: - Custom string convertible
extension Query.Item: CustomStringConvertible {

    /// A debug description showing the key and its values.
    public var description: String {
        "\(key): \(values?.description, default: "nil")"
    }
}

// MARK: - Query representable
extension Query.Item: QueryRepresentable {

    /// Wraps the item in a single-element collection to satisfy ``QueryRepresentable``.
    public var queryItems: CollectionOfOne<Query.Item> {
        CollectionOfOne(self)
    }
}

// MARK: - Static builders
extension Query.Item {

    /// Creates a value-less flag parameter, e.g. `?active`.
    ///
    /// - Parameter key: The parameter key.
    public static func flag(key: String) -> Query.Item {
        Query.Item(key: key)
    }

    /// Creates a query item with a single string value.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - value: The string value.
    public static func string(
        key: String,
        value: String
    ) -> Query.Item {

        Query.Item(
            key: key,
            values: [value]
        )
    }

    /// Creates a query item with a single integer value.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - value: The integer value.
    public static func int(
        key: String,
        value: Int
    ) -> Query.Item {

        Query.Item(
            key: key,
            values: [String(value)]
        )
    }

    /// Creates a query item with a single double value.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - value: The double value.
    public static func double(
        key: String,
        value: Double
    ) -> Query.Item {

        Query.Item(
            key: key,
            values: [value.description]
        )
    }

    /// Creates a query item with a single boolean value.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - value: The boolean value, serialised as `"true"` or `"false"`.
    public static func bool(
        key: String,
        value: Bool
    ) -> Query.Item {

        Query.Item(
            key: key,
            values: [value.description]
        )
    }

    /// Creates a query item with multiple string values, producing repeated keys in the query string.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - values: The string values.
    public static func string(
        key: String,
        values: some Sequence<String>
    ) -> Query.Item {

        Query.Item(
            key: key,
            values: Array(values)
        )
    }

    /// Creates a query item with multiple integer values, producing repeated keys in the query string.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - values: The integer values.
    public static func int(
        key: String,
        values: some Sequence<Int>
    ) -> Query.Item {

        Query.Item(
            key: key,
            values: values.map { String($0) }
        )
    }

    /// Creates a query item with multiple double values, producing repeated keys in the query string.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - values: The double values.
    public static func double(
        key: String,
        values: some Sequence<Double>
    ) -> Query.Item {

        Query.Item(
            key: key,
            values: values.map(\.description)
        )
    }

    /// Creates a query item with multiple boolean values, producing repeated keys in the query string.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - values: The boolean values, each serialised as `"true"` or `"false"`.
    public static func bool(
        key: String,
        values: some Sequence<Bool>
    ) -> Query.Item {

        Query.Item(
            key: key,
            values: values.map(\.description)
        )
    }
}
