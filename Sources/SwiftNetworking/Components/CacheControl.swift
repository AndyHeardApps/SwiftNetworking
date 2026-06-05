
/// A `Cache-Control` directive for an HTTP header.
///
/// `CacheControl` is generic over an optional associated value. Directives
/// with no value — like `no-cache` — use ``EmptyAssociatedValue``. Directives
/// that carry a parameter — like `max-age` — use a concrete type such as `UInt`.
///
/// Use the static factories for common directives, or construct one directly for
/// anything else. Build a `Cache-Control` header field via
/// ``Headers/cacheControl(_:)-2v24v``:
///
/// ```swift
/// Endpoint()
///     .headers {
///         Headers()
///             .cacheControl(.maxAge(3600))
///             .cacheControl(.noStore)
///     }
/// ```
///
/// - SeeAlso: ``Headers/cacheControl(_:)-2v24v``
public struct CacheControl<AssociatedValue: CustomStringConvertible & Hashable>: Hashable {

    // MARK: - Properties

    /// The directive token, e.g. `"max-age"`.
    public let rawValue: String

    /// The directive's parameter value, or ``EmptyAssociatedValue`` if there is none.
    public let associatedValue: AssociatedValue

    // MARK: - Initialiser

    /// Creates a directive without an associated value.
    ///
    /// - Parameter rawValue: The directive token, e.g. `"no-cache"`.
    public init(_ rawValue: String)
    where AssociatedValue == EmptyAssociatedValue
    {
        self.rawValue = rawValue
        self.associatedValue = EmptyAssociatedValue()
    }

    /// Creates a directive with an associated value.
    ///
    /// - Parameters:
    ///   - rawValue: The directive token, e.g. `"max-age"`.
    ///   - associatedValue: The parameter value serialised alongside the token.
    public init(
        _ rawValue: String,
        _ associatedValue: AssociatedValue
    ) {
        self.rawValue = rawValue
        self.associatedValue = associatedValue
    }
}

// MARK: - Expressible by string literal
extension CacheControl: ExpressibleByUnicodeScalarLiteral where AssociatedValue == EmptyAssociatedValue {}
extension CacheControl: ExpressibleByExtendedGraphemeClusterLiteral where AssociatedValue == EmptyAssociatedValue {}

extension CacheControl: ExpressibleByStringLiteral where AssociatedValue == EmptyAssociatedValue {

    /// Creates a directive without an associated value from a string literal.
    ///
    /// - Parameter value: The directive token.
    public init(stringLiteral value: String) {
        self.rawValue = value
        self.associatedValue = EmptyAssociatedValue()
    }
}

// MARK: - Custom string convertible
extension CacheControl: CustomStringConvertible {

    /// The serialised directive string, e.g. `"max-age=3600"` or `"no-cache"`.
    public var description: String {

        if associatedValue is EmptyAssociatedValue {
            rawValue
        } else {
            "\(rawValue)=\(associatedValue.description)"
        }
    }
}

// MARK: - Types
extension CacheControl {

    /// `max-age=<seconds>` — responses are considered fresh for this many seconds.
    ///
    /// - Parameter seconds: The maximum age in seconds.
    public static func maxAge(_ seconds: UInt) -> CacheControl<UInt> {

        CacheControl<UInt>(
            "max-age",
            seconds
        )
    }

    /// `max-stale=<seconds>` — the client accepts stale responses up to this many seconds old.
    ///
    /// - Parameter seconds: The maximum staleness tolerance in seconds.
    public static func maxStale(_ seconds: UInt) -> CacheControl<UInt> {

        CacheControl<UInt>(
            "max-stale",
            seconds
        )
    }

    /// `min-fresh=<seconds>` — the client requires a response that stays fresh for at least this long.
    ///
    /// - Parameter seconds: The minimum remaining freshness in seconds.
    public static func minFresh(_ seconds: UInt) -> CacheControl<UInt> {

        CacheControl<UInt>(
            "min-fresh",
            seconds
        )
    }

    /// `no-cache` — forces revalidation with the origin server before returning a cached response.
    public static var noCache: CacheControl<EmptyAssociatedValue> {
        CacheControl<EmptyAssociatedValue>("no-cache")
    }

    /// `no-store` — prevents the response from being stored in any cache.
    public static var noStore: CacheControl<EmptyAssociatedValue> {
        CacheControl<EmptyAssociatedValue>("no-store")
    }

    /// `no-transform` — prohibits intermediaries from modifying the response body.
    public static var noTransform: CacheControl<EmptyAssociatedValue> {
        CacheControl<EmptyAssociatedValue>("no-transform")
    }

    /// `stale-if-error` — the client accepts a stale response when the origin server returns an error.
    public static var staleIfError: CacheControl<EmptyAssociatedValue> {
        CacheControl<EmptyAssociatedValue>("stale-if-error")
    }
}

// MARK: - Empty associated value

/// A placeholder for ``CacheControl`` directives that carry no parameter value.
public struct EmptyAssociatedValue: CustomStringConvertible, Hashable {

    /// An empty string — `EmptyAssociatedValue` serialises to nothing.
    public var description: String {
        ""
    }
}
