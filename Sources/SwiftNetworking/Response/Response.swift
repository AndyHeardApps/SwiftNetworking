import Foundation

/// An HTTP response with a typed content body.
///
/// `Response` carries the status code, headers, and decoded content from a
/// completed request. The `Content` type parameter is determined by the
/// response decoder attached to the request — `Data` by default, or a custom
/// type when `.decode(_:)` is applied.
///
/// ```swift
/// let response = try await client.send(
///     Endpoint()
///         .baseURL(#url("https://api.example.com"))
///         .path {
///             "users"
///             userId
///         }
///         .decode(User.self)
/// )
///
/// guard response.statusCode.isSuccess else { throw response.statusCode }
/// let user = response.content
/// ```
///
/// - SeeAlso: ``StatusCode``, ``Headers``, ``Client/send(_:)``
public struct Response<Content> {

    // MARK: - Properties

    /// The HTTP status code.
    public let statusCode: StatusCode

    /// The response header fields.
    public let headers: Headers

    /// The decoded response content.
    public let content: Content

    // MARK: - Initializer

    /// Creates a response with the given components.
    ///
    /// - Parameters:
    ///   - statusCode: The HTTP status code.
    ///   - headers: The response header fields.
    ///   - content: The decoded response content.
    @inlinable
    public init(
        statusCode: StatusCode,
        headers: Headers,
        content: Content
    ) {

        self.statusCode = statusCode
        self.headers = headers
        self.content = content
    }
}

// MARK: - Sendable
extension Response: Sendable where Content: Sendable {}

// MARK: - Custom string convertible
extension Response: CustomStringConvertible {

    /// A multi-line debug description including status, headers, and content.
    public var description: String {

        """
        Response {
            statusCode: \(statusCode)
            headers: \(headers.description.newlined().inset(by: 1))
            content: \(String(describing: content))
        }
        """
    }
}

// MARK: - Content mapping
extension Response {

    /// Returns a new response by transforming the content.
    ///
    /// The status code and headers are preserved unchanged.
    ///
    /// - Parameter transform: A closure that maps the current content to a new value.
    /// - Returns: A new `Response` with the transformed content.
    /// - Throws: Rethrows any error from `transform`.
    @inlinable
    func map<NewContent, Failure: Error>(
        _ transform: (Content) throws(Failure) -> NewContent
    ) throws(Failure) -> Response<NewContent> {

        Response<NewContent>(
            statusCode: statusCode,
            headers: headers,
            content: try transform(content)
        )
    }
}
