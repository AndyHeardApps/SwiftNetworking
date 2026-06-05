import Foundation
import SwiftNetworking

/// A pre-configured response returned by ``MockNetworkSession`` for data and upload tasks.
///
/// Use the static factory methods to build responses — `.json(_:)`, `.text(_:)`, `.ok()`, and
/// `.failure(_:)` cover the most common test scenarios. Pass the result to ``MockNetworkSession/stub(_:_:)``.
///
/// ```swift
/// session.stub(.method(.get), .json(User(id: 1, name: "Alice")))
/// session.stub(.method(.delete), .ok())
/// session.stub(.method(.post), .failure(.unexpectedStatusCode(.internalServerError)))
/// ```
public struct MockResponse: Sendable {

    // MARK: - Properties

    /// The underlying result this response carries.
    public let result: Result<Response<Data>, SwiftNetworkingError>

    // MARK: - Initializer

    /// Creates a response wrapping the given result.
    ///
    /// - Parameter result: The success or failure result to return when this response is consumed.
    public init(_ result: Result<Response<Data>, SwiftNetworkingError>) {
        self.result = result
    }
}

// MARK: - Builders
extension MockResponse {

    /// Returns a response with the given status code, headers, and body.
    ///
    /// - Parameters:
    ///   - statusCode: The HTTP status code to return.
    ///   - headers: Additional response headers. Defaults to empty.
    ///   - body: The response body bytes. Defaults to empty.
    public static func status(
        _ statusCode: StatusCode,
        headers: Headers = Headers(),
        body: Data = Data()
    ) -> MockResponse {

        MockResponse(.success(Response(
            statusCode: statusCode,
            headers: headers,
            content: body
        )))
    }

    /// Returns a 200 OK response.
    ///
    /// - Parameters:
    ///   - headers: Additional response headers. Defaults to empty.
    ///   - body: The response body bytes. Defaults to empty.
    public static func ok(
        headers: Headers = Headers(),
        body: Data = Data()
    ) -> MockResponse {

        status(
            .ok,
            headers: headers,
            body: body
        )
    }

    /// Returns a response whose body is the given data, with an explicit `Content-Type` header.
    ///
    /// - Parameters:
    ///   - data: The raw response body.
    ///   - statusCode: The HTTP status code. Defaults to `.ok`.
    ///   - contentType: The `Content-Type` header value. Defaults to `application/octet-stream`.
    ///   - headers: Additional response headers. Defaults to empty.
    public static func data(
        _ data: Data,
        status statusCode: StatusCode = .ok,
        contentType: ContentType = .octetStream,
        headers: Headers = Headers()
    ) -> MockResponse {

        status(
            statusCode,
            headers: headers.contentType(contentType),
            body: data
        )
    }

    /// Returns a `text/plain` response whose body is the UTF-8 encoding of the given string.
    ///
    /// - Parameters:
    ///   - string: The text to return as the response body.
    ///   - statusCode: The HTTP status code. Defaults to `.ok`.
    ///   - headers: Additional response headers. Defaults to empty.
    public static func text(
        _ string: String,
        status statusCode: StatusCode = .ok,
        headers: Headers = Headers()
    ) -> MockResponse {

        data(
            Data(string.utf8),
            status: statusCode,
            contentType: .textPlain,
            headers: headers
        )
    }

    /// Returns an `application/json` response whose body is the JSON encoding of `value`.
    ///
    /// If encoding fails, the returned response carries the encoding error as a failure so the
    /// test sees an immediate ``SwiftNetworkingError`` rather than a silent empty body.
    ///
    /// - Parameters:
    ///   - value: The `Encodable` value to JSON-encode as the response body.
    ///   - statusCode: The HTTP status code. Defaults to `.ok`.
    ///   - headers: Additional response headers. Defaults to empty.
    ///   - encoder: The encoder to use. Defaults to `JSONEncoder()`.
    public static func json(
        _ value: some Encodable,
        status statusCode: StatusCode = .ok,
        headers: Headers = Headers(),
        encoder: JSONEncoder = JSONEncoder()
    ) -> MockResponse {

        let body: Data
        do {
            body = try encoder.encode(value)
        } catch {
            return MockResponse(.failure(.encoding(.jsonSerializationFailed("MockResponse.json", error))))
        }

        return data(
            body,
            status: statusCode,
            contentType: .json,
            headers: headers
        )
    }

    /// Returns a response that fails with the given error.
    ///
    /// - Parameter error: The error to throw at the call site.
    public static func failure(_ error: SwiftNetworkingError) -> MockResponse {
        MockResponse(.failure(error))
    }

    // MARK: - Common statuses

    /// A 401 Unauthorized response with an empty body.
    public static var unauthorized: MockResponse {
        status(.unauthorized)
    }

    /// A 404 Not Found response with an empty body.
    public static var notFound: MockResponse {
        status(.notFound)
    }

    /// A 500 Internal Server Error response with an empty body.
    public static var serverError: MockResponse {
        status(.internalServerError)
    }
}
