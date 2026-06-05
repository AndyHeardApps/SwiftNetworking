import Foundation
import OrderedCollections

/// An ordered collection of URL query parameters.
///
/// `Query` preserves insertion order and merges repeated keys, so multiple
/// values for the same key are combined into a single ``Query/Item``. Use it
/// wherever query parameters are needed: on individual requests, as a client-level
/// default, or as input to the query-string `+` operator.
///
/// There are several construction paths:
///
/// ```swift
/// // Dictionary literal
/// let query: Query = ["page": 1, "per_page": 20]
///
/// // String literal — parses a query string
/// let query: Query = "page=1&per_page=20"
///
/// // @QueryBuilder closure
/// Endpoint()
///     .query {
///         Query.Item.int(key: "page", value: page)
///         Query.Item.int(key: "per_page", value: pageSize)
///     }
/// ```
///
/// - SeeAlso: ``Query/Item``, ``QueryRepresentable``, ``Request/query(_:)-3i0xs``
public struct Query: Hashable, Sendable, QueryRepresentable {

    // MARK: - Properties
    private var _queryItems: OrderedDictionary<String, Item>

    // MARK: - Initializers

    /// Creates an empty query.
    public init() {
        self._queryItems = [:]
    }

    /// Creates a query from a sequence of ``Query/Item`` values.
    ///
    /// Items with the same key are merged, combining their values.
    ///
    /// - Parameter queryItems: The items to include.
    public init(_ queryItems: some Sequence<Item>) {
        self.init(combining: queryItems)
    }

    /// Creates a query using a ``QueryBuilder`` closure.
    ///
    /// - Parameter query: A result builder that produces the query.
    public init(@QueryBuilder _ query: () -> Query) {
        self = query()
    }

    init(_ queryItems: OrderedDictionary<String, Item>) {
        self._queryItems = queryItems
    }

    init(combining allQueryItems: some Sequence<Item>) {

        var queryItems: OrderedDictionary<String, Item> = [:]

        for queryItem in allQueryItems {
            var existingQueryItem = queryItems[queryItem.key, default: Item(key: queryItem.key)]

            if
                let values = queryItem.values,
                !values.isEmpty
            {
                existingQueryItem = Item(
                    key: existingQueryItem.key,
                    values: (existingQueryItem.values ?? []) + values
                )
            }

            queryItems[existingQueryItem.key] = existingQueryItem
        }

        self.init(queryItems)
    }
}

// MARK: - Expressible by string literal
extension Query: ExpressibleByStringLiteral {

    /// Creates a query by parsing a `key=value&...` query string.
    ///
    /// - Parameter value: A URL query string, e.g. `"page=1&per_page=20"`.
    public init(stringLiteral value: String) {

        let allQueryItems = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: "&")
            .map { Item(stringLiteral: $0) }

        self.init(combining: allQueryItems)
    }
}

// MARK: - Expressible by dictionary literal
extension Query: ExpressibleByDictionaryLiteral {

    /// Creates a query from a dictionary literal.
    ///
    /// - Parameter elements: Key-value pairs where the value may be `nil` for flag parameters.
    public init(dictionaryLiteral elements: (any StringProtocol, (any CustomStringConvertible)?)...) {

        let queryItems = elements.map { key, value in
            Item(
                key: key,
                values: value.map { [$0.description] }
            )
        }

        self.init(combining: queryItems)
    }
}

// MARK: - Expressible by array literal
extension Query: ExpressibleByArrayLiteral {

    /// Creates a query from an array literal of key-value tuples.
    ///
    /// - Parameter elements: Key-value tuples where the value may be `nil` for flag parameters.
    public init(arrayLiteral elements: (any StringProtocol, (any CustomStringConvertible)?)...) {

        let queryItems = elements.map { key, value in
            Item(
                key: key,
                values: value.map { [$0.description] }
            )
        }

        self.init(combining: queryItems)
    }
}

// MARK: - Custom string convertible
extension Query: CustomStringConvertible {

    /// A multi-line debug description of all query items.
    public var description: String {

        guard !_queryItems.isEmpty else {
            return "Query { (empty) }"
        }

        let lines = _queryItems.values
            .map(\.description)
            .joined(separator: "\n")
            .inset(by: 1)
        return "Query {\n\(lines)\n}"
    }
}

// MARK: - Sequence
extension Query: Sequence {

    /// An iterator over the query's items in insertion order.
    public func makeIterator() -> [Item].Iterator {
        _queryItems.map(\.value).makeIterator()
    }
}

// MARK: - Query management
extension Query {

    /// Appends a value to the parameter with the given key, in place.
    ///
    /// If no parameter with the key exists it is created. Passing `nil` creates a flag
    /// parameter with no value.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - value: The value to append, or `nil` for a flag.
    public mutating func append(
        key: String,
        value: (any CustomStringConvertible)? = nil
    ) {

        var queryItem = _queryItems[key, default: Item(key)]

        if let value {
            var values = queryItem.values ?? []
            values.append(value.description)
            queryItem = Item(
                key: key,
                values: values
            )
        }

        _queryItems[key] = queryItem
    }

    /// Returns a new query with a value appended to the parameter with the given key.
    ///
    /// - Parameters:
    ///   - key: The parameter key.
    ///   - value: The value to append, or `nil` for a flag.
    /// - Returns: A new `Query` with the parameter updated.
    public func appending(
        key: String,
        value: (any CustomStringConvertible)? = nil
    ) -> Query {

        var queryItems = _queryItems
        var queryItem = queryItems[key, default: Item(key)]

        if let value {
            var values = queryItem.values ?? []
            values.append(value.description)
            queryItem = Item(
                key: key,
                values: values
            )
        }

        queryItems[key] = queryItem

        return Query(queryItems)
    }

    /// Removes the parameter with the given key, in place.
    ///
    /// - Parameter key: The parameter key to remove.
    /// - Returns: The removed item, or `nil` if the key was not present.
    @discardableResult
    public mutating func remove(key: String) -> Item? {
        _queryItems.removeValue(forKey: key)
    }

    /// Returns a new query with the parameter for the given key removed.
    ///
    /// - Parameter key: The parameter key to remove.
    /// - Returns: A new `Query` without the specified key.
    public func removing(key: String) -> Query {

        var queryItems = _queryItems
        queryItems.removeValue(forKey: key)

        return Query(queryItems)
    }

    /// Returns the item for the given key, or `nil` if it is not present.
    ///
    /// - Parameter key: The parameter key to look up.
    public func item(withKey key: String) -> Item? {
        _queryItems[key]
    }

    /// All query items in insertion order.
    public var queryItems: [Item] {
        _queryItems.map(\.value)
    }
}

// MARK: - Summation
extension Query {

    /// Concatenates two queries.
    ///
    /// Items from `rhs` are merged into `lhs`: values for shared keys are combined.
    ///
    /// - Parameters:
    ///   - lhs: The base query.
    ///   - rhs: A ``QueryRepresentable`` to merge in.
    /// - Returns: A new `Query` combining both operands.
    public static func +(
        lhs: consuming Self,
        rhs: borrowing some QueryRepresentable
    ) -> Self {
        Query(combining: lhs.queryItems + rhs.queryItems)
    }
}
