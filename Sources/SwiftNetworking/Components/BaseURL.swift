
/// The base URL of an HTTP request — scheme, host, optional port, and optional path prefix.
///
/// Construct a `BaseURL` with the ``url(_:)`` macro when the value is known at compile time,
/// or with the memberwise initialiser when the components are dynamic:
///
/// ```swift
/// // Compile-time validated literal
/// let base = #url("https://api.example.com")
///
/// // Dynamic construction
/// let base = BaseURL(scheme: "https", host: hostname, port: 8080)
/// ```
///
/// A `BaseURL` set on a ``Client`` acts as the default for all requests that don't
/// provide their own. A `BaseURL` set on an individual request overrides the client-level value.
///
/// - SeeAlso: ``url(_:)``, ``Client/baseURL(_:)``, ``Request/baseURL(_:)``
public struct BaseURL: Hashable, Sendable {

    // MARK: - Properties

    /// The URL scheme, e.g. `"https"`.
    public let scheme: String

    /// The host, e.g. `"api.example.com"`.
    public let host: String

    /// The port number, or `nil` to use the scheme's default.
    public let port: UInt?

    /// A path prefix appended before every request path.
    public let path: Path?

    // MARK: - Initialiser

    /// Creates a `BaseURL` from its components.
    ///
    /// - Parameters:
    ///   - scheme: The URL scheme, e.g. `"https"`.
    ///   - host: The host, e.g. `"api.example.com"`.
    ///   - port: The port number, or `nil` to use the scheme default.
    ///   - path: A path prefix prepended to every request path, or `nil` for no prefix.
    public init(
        scheme: String,
        host: String,
        port: UInt? = nil,
        path: Path? = nil
    ) {

        self.scheme = scheme
        self.host = host
        self.port = port
        self.path = path
    }
}

// MARK: - Custom string convertible
extension BaseURL: CustomStringConvertible {

    /// A multi-line debug description of the base URL's components.
    public var description: String {

        """
        BaseURL {
            scheme: \(scheme)
            host: \(host)
            port: \(port, default: "nil")
            path: \(path, default: "nil")
        }
        """
    }
}
