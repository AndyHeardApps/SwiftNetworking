import Foundation

/// A ``ResponseModifier`` that decodes response body `Data` into a `String`.
///
/// Use ``Request/decodeString(encoding:)`` rather than constructing this directly.
@usableFromInline
struct StringResponse: ResponseModifier {

    // MARK: - Properties
    @usableFromInline let encoding: String.Encoding

    // MARK: - Initializer
    @usableFromInline
    init(encoding: String.Encoding) {
        self.encoding = encoding
    }

    // MARK: - Modify
    @inlinable
    func modify(_ response: consuming Response<Data>) throws(SwiftNetworkingError) -> Response<String> {

        guard let string = String(data: response.content, encoding: encoding) else {
            throw .decoding(.invalidStringEncoding(encoding))
        }

        return response.map { _ in
            string
        }
    }
}

// MARK: - Custom string convertible
extension StringResponse: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "StringResponse(encoding: \(encoding))"
    }
}

// MARK: - Request extension
extension Request {

    /// Decodes the response body as a `String`.
    ///
    /// Use this for endpoints that return plain text rather than JSON. The default encoding
    /// is UTF-8, which covers the vast majority of text APIs.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("status/message")
    ///     .decodeString()
    /// ```
    ///
    /// - Parameter encoding: The string encoding to apply. Defaults to `.utf8`.
    /// - Returns: A modified request whose output is the decoded `String`.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the data cannot be decoded with the given encoding.
    @inlinable
    public consuming func decodeString(
        encoding: String.Encoding = .utf8
    ) -> some Request<String> {
        response(StringResponse(encoding: encoding))
    }
}
