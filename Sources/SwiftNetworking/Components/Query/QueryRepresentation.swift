
/// A type that can be expressed as URL query items.
///
/// Conform to `QueryRepresentable` to use your own types directly anywhere a
/// ``Query`` is expected — in ``Request/query(_:)-3i0xs``, ``Query``'s `+` operator,
/// and result builder blocks.
///
/// The requirement is a sequence of ``Query/Item`` values. Dictionary and array
/// conformances are provided so you can write query parameters inline without
/// creating a full ``Query`` value.
///
/// - SeeAlso: ``Query``, ``Request/query(_:)-3i0xs``
public protocol QueryRepresentable {

    // MARK: - Associated types

    /// The sequence type produced by ``queryItems``.
    associatedtype QueryItems: Sequence<Query.Item> = [Query.Item]

    // MARK: - Properties

    /// The query expressed as an array of ``Query/Item`` values.
    var queryItems: QueryItems { get }
}

// MARK: - Custom string convertible
extension QueryRepresentable where Self: CustomStringConvertible {

    /// A debug description of the query items, one per line.
    public var description: String {

        queryItems.map { value in
            value.description
        }
        .joined(separator: "\n")
    }
}

// MARK: - Dictionary conformance
extension Dictionary: QueryRepresentable where Key == String, Value == (any CustomStringConvertible)? {

    /// Maps each key-value pair to a ``Query/Item``.
    public var queryItems: [Query.Item] {

        map { key, value in
            Query.Item(
                key: key,
                values: value.map { [$0.description] }
            )
        }
    }
}

// MARK: - Array conformance
extension Array: QueryRepresentable where Element == (String, (any CustomStringConvertible)?) {

    /// Maps each tuple to a ``Query/Item``.
    public var queryItems: [Query.Item] {

        map { key, value in
            Query.Item(
                key: key,
                values: value.map { [$0.description] }
            )
        }
    }
}

// MARK: - String conformance
extension String: QueryRepresentable {

    /// Parses a `key=value&...` query string into ``Query/Item`` values.
    public var queryItems: [Query.Item] {
        Query(stringLiteral: self).queryItems
    }
}
