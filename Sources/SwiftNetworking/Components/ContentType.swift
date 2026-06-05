
/// An HTTP `Content-Type` or `Accept` media type.
///
/// Use the static properties for common types, or initialise directly from a
/// string literal for anything else:
///
/// ```swift
/// Endpoint()
///     .headers {
///         Headers()
///             .contentType(.json)
///             .accept(.json)
///     }
/// ```
///
/// - SeeAlso: ``Headers/contentType(_:)-4rdlv``, ``Headers/accept(_:)-6jdsh``
public struct ContentType: Hashable {

    // MARK: - Properties

    /// The raw MIME type string, e.g. `"application/json"`.
    public let rawValue: String

    // MARK: - Initialiser

    /// Creates a `ContentType` from a raw MIME type string.
    ///
    /// - Parameter rawValue: A valid MIME type string, e.g. `"application/json"`.
    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

// MARK: - Expressible by string literal
extension ContentType: ExpressibleByStringLiteral {

    /// Creates a `ContentType` from a string literal.
    ///
    /// - Parameter value: A valid MIME type string.
    public init(stringLiteral value: String) {
        self.rawValue = value
    }
}

// MARK: - Custom string convertible
extension ContentType: CustomStringConvertible {

    /// The raw MIME type string.
    public var description: String {
        rawValue
    }
}

// MARK: - Types
extension ContentType {

    /// `application/octet-stream` — arbitrary binary data.
    public static var octetStream: ContentType {
        "application/octet-stream"
    }

    /// `application/json` — JSON-encoded data.
    public static var json: ContentType {
        "application/json"
    }

    /// `text/plain` — plain text.
    public static var textPlain: ContentType {
        "text/plain"
    }

    /// `text/html` — HTML document.
    public static var textHTML: ContentType {
        "text/html"
    }

    /// `application/xml` — XML document.
    public static var xml: ContentType {
        "application/xml"
    }

    /// `application/x-www-form-urlencoded` — URL-encoded form data.
    public static var formURLEncoded: ContentType {
        "application/x-www-form-urlencoded"
    }

    /// `multipart/form-data` — multipart form data, used for file uploads.
    public static var multipartFormData: ContentType {
        "multipart/form-data"
    }

    /// `image/jpeg` — JPEG image.
    public static var imageJPEG: ContentType {
        "image/jpeg"
    }

    /// `image/png` — PNG image.
    public static var imagePNG: ContentType {
        "image/png"
    }

    /// `application/pdf` — PDF document.
    public static var pdf: ContentType {
        "application/pdf"
    }

    /// `text/event-stream` — Server-Sent Events stream.
    public static var eventStream: ContentType {
        "text/event-stream"
    }
}
