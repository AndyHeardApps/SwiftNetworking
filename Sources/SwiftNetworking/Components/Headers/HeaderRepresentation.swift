
/// A type that can be expressed as HTTP header fields.
///
/// Conform to `HeaderRepresentable` to use your own types directly anywhere
/// ``Headers`` are expected — in ``Request/headers(_:)-3e7p1``, ``Headers``'s `+` operator,
/// and result builder blocks.
///
/// The requirement is a sequence of ``Headers/Header`` values. Dictionary and array
/// conformances let you write headers inline without constructing a full ``Headers`` value:
///
/// ```swift
/// Endpoint()
///     .headers(["X-App-Version": "2.0"])
/// ```
///
/// - SeeAlso: ``Headers``, ``Request/headers(_:)-3e7p1``
public protocol HeaderRepresentable {

    // MARK: - Associated types

    /// The sequence type produced by ``headers``.
    associatedtype HeaderValues: Sequence<Headers.Header> = [Headers.Header]

    // MARK: - Properties

    /// The headers expressed as a sequence of ``Headers/Header`` values.
    var headers: HeaderValues { get }
}

// MARK: - Custom string convertible
extension HeaderRepresentable where Self: CustomStringConvertible {

    /// A debug description formed by joining the description of each header field.
    public var description: String {
        headers.map(\.description)
            .joined(separator: "\n")
    }
}

// MARK: - Dictionary conformance
extension Dictionary: HeaderRepresentable where Key == Headers.Key, Value == any CustomStringConvertible {

    /// Maps each key-value pair to a ``Headers/Header``.
    public var headers: [Headers.Header] {

        map { key, value in
            Headers.Header(
                key: key,
                value: value.description
            )
        }
    }
}

// MARK: - Array conformance
extension Array: HeaderRepresentable where Element == (Headers.Key, any CustomStringConvertible) {

    /// Maps each tuple to a ``Headers/Header``.
    public var headers: [Headers.Header] {

        map { key, value in
            Headers.Header(
                key: key,
                value: value.description
            )
        }
    }
}
