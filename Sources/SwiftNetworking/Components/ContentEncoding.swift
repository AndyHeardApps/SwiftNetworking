
/// A `Content-Encoding` or `Accept-Encoding` token.
///
/// Use the static properties for standard encodings, or initialise from a string
/// literal for custom ones. Apply encodings to headers via
/// ``Headers/contentEncoding(_:)-5y84q`` and ``Headers/acceptEncoding(_:)-2f9aw``.
///
/// ```swift
/// Endpoint()
///     .headers {
///         Headers()
///             .acceptEncoding(.gzip, .br)
///     }
/// ```
///
/// - SeeAlso: ``Headers/acceptEncoding(_:)-2f9aw``, ``Headers/contentEncoding(_:)-5y84q``
public struct ContentEncoding: Hashable {

    // MARK: - Properties

    /// The encoding token, e.g. `"gzip"`.
    public let rawValue: String

    // MARK: - Initialiser

    /// Creates a `ContentEncoding` from a raw token string.
    ///
    /// - Parameter rawValue: The encoding token, e.g. `"gzip"`.
    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

// MARK: - Expressible by string literal
extension ContentEncoding: ExpressibleByStringLiteral {

    /// Creates a `ContentEncoding` from a string literal.
    ///
    /// - Parameter value: The encoding token.
    public init(stringLiteral value: String) {
        self.rawValue = value
    }
}

// MARK: - Custom string convertible
extension ContentEncoding: CustomStringConvertible {

    /// The raw encoding token string.
    public var description: String {
        rawValue
    }
}

// MARK: - Types
extension ContentEncoding {

    /// `gzip` — GZIP compression.
    public static var gzip: ContentEncoding {
        "gzip"
    }

    /// `compress` — LZW compression (rarely used in practice).
    public static var compress: ContentEncoding {
        "compress"
    }

    /// `deflate` — zlib DEFLATE compression.
    public static var deflate: ContentEncoding {
        "deflate"
    }

    /// `br` — Brotli compression.
    public static var br: ContentEncoding {
        "br"
    }

    /// `zstd` — Zstandard compression.
    public static var zstd: ContentEncoding {
        "zstd"
    }

    /// `dcb` — Dictionary-Compressed Brotli.
    public static var dcb: ContentEncoding {
        "dcb"
    }

    /// `dcz` — Dictionary-Compressed Zstandard.
    public static var dcz: ContentEncoding {
        "dcz"
    }

    /// `identity` — no compression or transformation applied.
    public static var identity: ContentEncoding {
        "identity"
    }
}
