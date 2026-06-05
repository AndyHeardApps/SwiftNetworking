
extension Headers {

    /// A case-insensitive HTTP header field name.
    ///
    /// `Key` normalises its raw value to title-case on initialisation, so
    /// `"content-type"`, `"Content-Type"`, and `"CONTENT-TYPE"` all compare equal.
    ///
    /// Use a string literal to create ad-hoc keys, or reach for the static properties
    /// for standard field names:
    ///
    /// ```swift
    /// let key: Headers.Key = "X-Custom-Header"
    /// let standardKey = Headers.Key.authorization
    /// ```
    ///
    /// - SeeAlso: ``Headers``
    public struct Key: Hashable, Sendable {

        // MARK: - Properties

        /// The title-cased header field name.
        public let rawValue: String

        // MARK: - Initialiser

        /// Creates a header key from a string, normalising to title case.
        ///
        /// - Parameter rawValue: The header field name.
        public init(_ rawValue: some StringProtocol) {
            self.rawValue = rawValue.capitalized
        }
    }
}

// MARK: - Expressible by string literal
extension Headers.Key: ExpressibleByStringLiteral {

    /// Creates a header key from a string literal.
    ///
    /// - Parameter value: The header field name.
    public init(stringLiteral value: String) {
        self.init(value)
    }
}

// MARK: - Custom string convertible
extension Headers.Key: CustomStringConvertible {

    /// The title-cased header field name.
    public var description: String {
        rawValue
    }
}

// MARK: - Common Headers
extension Headers.Key {

    /// `Content-Type`
    public static var contentType: Self {
        "Content-Type"
    }

    /// `Authorization`
    public static var authorization: Self {
        "Authorization"
    }

    /// `Accept`
    public static var accept: Self {
        "Accept"
    }

    /// `User-Agent`
    public static var userAgent: Self {
        "User-Agent"
    }

    /// `Content-Length`
    public static var contentLength: Self {
        "Content-Length"
    }

    /// `Content-Range`
    public static var contentRange: Self {
        "Content-Range"
    }

    /// `Cache-Control`
    public static var cacheControl: Self {
        "Cache-Control"
    }

    /// `If-Modified-Since`
    public static var ifModifiedSince: Self {
        "If-Modified-Since"
    }

    /// `Last-Modified`
    public static var lastModified: Self {
        "Last-Modified"
    }

    /// `ETag`
    public static var etag: Self {
        "ETag"
    }

    /// `If-None-Match`
    public static var ifNoneMatch: Self {
        "If-None-Match"
    }

    /// `Location`
    public static var location: Self {
        "Location"
    }

    /// `X-Requested-With`
    public static var xRequestedWith: Self {
        "X-Requested-With"
    }

    /// `Accept-Encoding`
    public static var acceptEncoding: Self {
        "Accept-Encoding"
    }

    /// `Content-Encoding`
    public static var contentEncoding: Self {
        "Content-Encoding"
    }

    /// `Accept-Language`
    public static var acceptLanguage: Self {
        "Accept-Language"
    }

    /// `Content-Language`
    public static var contentLanguage: Self {
        "Content-Language"
    }

    /// `Connection`
    public static var connection: Self {
        "Connection"
    }

    /// `Content-Disposition`
    public static var contentDisposition: Self {
        "Content-Disposition"
    }

    /// `Last-Event-ID`
    public static var lastEventID: Self {
        "Last-Event-ID"
    }
}
