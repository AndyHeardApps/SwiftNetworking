import Foundation

/// A type used as a key for storing and retrieving values in ``ConfigurationValues``.
///
/// Each key is identified by its Swift type, so every conforming type must be unique.
/// The `@ConfigEntry` macro synthesises a conformance and adds a typed property on
/// ``ConfigurationValues``:
///
/// ```swift
/// extension ConfigurationValues {
///     @ConfigEntry
///     var retryLimit: Int = 3
/// }
/// ```
///
/// Read the value inside request and response modifiers using the ``Config`` property wrapper:
///
/// ```swift
/// struct MyModifier: ResponseModifier {
///     @Config(\.retryLimit) var limit
/// }
/// ```
///
/// - SeeAlso: ``ConfigurationValues``, ``Config``
public protocol ConfigurationKey {

    // MARK: - Associated types

    /// The type of value stored under this key. Must be `Sendable`.
    associatedtype Value: Sendable

    // MARK: - Static properties

    /// The value used when no explicit value has been set for this key.
    static var defaultValue: Self.Value { get }
}

// MARK: - Standard configuration keys
extension ConfigurationValues {
    
    /// The `JSONEncoder` used to serialise `Encodable` request bodies.
    ///
    /// Override to customise date encoding, key strategies, or output formatting.
    @ConfigEntry
    public var jsonEncoder: JSONEncoder = JSONEncoder()

    /// `JSONSerialization` writing options applied when encoding `[String: Any]` or `[Any]` bodies.
    @ConfigEntry
    public var jsonEncodingOptions: JSONSerialization.WritingOptions = []

    /// The `JSONDecoder` used to deserialise `Decodable` response bodies.
    ///
    /// Override to customise date decoding or key strategies.
    @ConfigEntry
    public var jsonDecoder: JSONDecoder = JSONDecoder()
}

// MARK: - Request default keys
extension ConfigurationValues {

    /// The base URL prepended to every request.
    ///
    /// Set via ``Client/baseURL(_:)`` or ``Request/baseURL(_:)``.
    @ConfigEntry
    public var baseURL: BaseURL? = nil

    /// Default headers merged into every request.
    ///
    /// Set via ``Client/defaultHeaders(_:)`` or ``Request/headers(_:)-9xqhz``.
    @ConfigEntry
    public var headers: Headers? = nil

    /// Default request timeout (connection + first byte).
    ///
    /// Set via ``Client/timeout(_:)`` or ``Request/timeout(_:)``.
    @ConfigEntry
    public var timeout: Duration? = nil

    /// Default cache policy for all requests.
    ///
    /// Set via ``Client/cachePolicy(_:)`` or ``Request/cachePolicy(_:)``.
    @ConfigEntry
    public var cachePolicy: CachePolicy? = nil

    /// Default query parameters merged into every request.
    ///
    /// Set via ``Client/defaultQuery(_:)`` or ``Request/query(_:)-3i0xs``.
    @ConfigEntry
    public var query: Query? = nil

    /// Default redirect policy for all requests.
    ///
    /// Set via ``Client/redirects(_:)`` or ``Request/redirects(_:)``.
    @ConfigEntry
    public var redirectPolicy: RedirectPolicy? = nil

    /// Default resource timeout (maximum total transfer duration).
    ///
    /// Set via ``Client/resourceTimeout(_:)`` or ``Request/resourceTimeout(_:)``.
    @ConfigEntry
    public var resourceTimeout: Duration? = nil
}
