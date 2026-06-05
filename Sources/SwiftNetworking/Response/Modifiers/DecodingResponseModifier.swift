import Foundation

/// A ``ResponseModifier`` that decodes JSON response data into a `Decodable` type.
///
/// Uses the ``ConfigurationValues/jsonDecoder`` configured on the client.
/// Use ``Request/decode(_:)`` rather than constructing this directly.
///
/// - SeeAlso: ``OptionalDecodingResponseModifier``, ``Request/decode(_:)``
@usableFromInline
struct DecodingResponseModifier<Output: Decodable>: ResponseModifier {

    // MARK: - Properties
    @Config(\.jsonDecoder) private var decoder

    // MARK: - Initializer
    @usableFromInline
    init() {}

    // MARK: - Modify
    @usableFromInline
    func modify(_ response: consuming Response<Data>) throws(SwiftNetworkingError) -> Response<Output> {

        if response.content.isEmpty {
            throw .decoding(.noContent(response.statusCode))
        }

        do {
            let value = try decoder.decode(
                Output.self,
                from: response.content
            )
            return Response(
                statusCode: response.statusCode,
                headers: response.headers,
                content: value
            )
        } catch let error as Swift.DecodingError {
            throw .decoding(.swiftDecodingError(error))
        } catch {
            throw .unknown(error)
        }
    }
}

// MARK: - Custom string convertible
extension DecodingResponseModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "DecodingResponseModifier<\(Output.self)>"
    }
}

// MARK: - Request extension
extension Request {

    /// Decodes the JSON response body into a `Decodable` type.
    ///
    /// This is the primary way to turn a raw HTTP response into a typed Swift value.
    /// The decoding uses the ``ConfigurationValues/jsonDecoder`` configured on the ``Client``.
    ///
    /// ```swift
    /// var body: some Request<User> {
    ///     Endpoint()
    ///         .baseURL(#url("https://api.example.com"))
    ///         .path {
    ///             "users"
    ///             userID
    ///         }
    ///         .method(.get)
    ///         .decode(User.self)
    /// }
    /// ```
    ///
    /// - Parameter type: The `Decodable` type to decode the response body into.
    /// - Returns: A modified request whose output is the decoded `ResponseContent`.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the body is empty or decoding fails.
    ///
    /// - SeeAlso: ``decodeOptional(_:)``, ``decodeVoid()``, ``decodeString(encoding:)``
    @inlinable
    public consuming func decode<ResponseContent: Decodable>(
        _ type: ResponseContent.Type
    ) -> some Request<ResponseContent> {
        response(DecodingResponseModifier<ResponseContent>())
    }
}

// MARK: - Response modifier extension
extension ResponseModifier where Self.Output == Data {

    /// Chains JSON decoding onto a ``ResponseModifier`` chain.
    ///
    /// Use this when building a modifier chain via ``Request/response(_:)`` rather than
    /// calling ``Request/decode(_:)`` directly:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("users")
    ///     .response(.data.assertSuccess().decode(User.self))
    /// ```
    ///
    /// - Parameter output: The `Decodable` type to decode the data into.
    /// - Returns: A ``ResponseModifier`` that decodes the upstream `Data` output.
    @inlinable
    public func decode<ResponseContent: Decodable>(
        _ output: ResponseContent.Type
    ) -> some ResponseModifier<Input, ResponseContent> {
        modifier(DecodingResponseModifier<ResponseContent>())
    }
}
