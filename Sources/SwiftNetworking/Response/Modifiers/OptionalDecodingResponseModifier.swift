import Foundation

/// A ``ResponseModifier`` that decodes a JSON body into an optional `Decodable` type.
///
/// Returns `nil` when the response body is empty, and decodes normally otherwise.
/// Use ``Request/decodeOptional(_:)`` rather than constructing this directly.
///
/// - SeeAlso: ``DecodingResponseModifier``, ``Request/decodeOptional(_:)``
@usableFromInline
struct OptionalDecodingResponseModifier<Output: Decodable>: ResponseModifier {

    // MARK: - Properties
    @Config(\.jsonDecoder) private var decoder

    // MARK: - Initializer
    @usableFromInline
    init() {}

    // MARK: - Modify
    @usableFromInline
    func modify(_ response: consuming Response<Data>) throws(SwiftNetworkingError) -> Response<Output?> {
        
        guard !response.content.isEmpty else {
            return response.map { _ -> Output? in
                nil
            }
        }

        do {
            let value = try decoder.decode(
                Output.self,
                from: response.content
            )
            return response.map { _ -> Output? in
                value
            }
        } catch let error as Swift.DecodingError {
            throw .decoding(.swiftDecodingError(error))
        } catch {
            throw .unknown(error)
        }
    }
}

// MARK: - Custom string convertible
extension OptionalDecodingResponseModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "OptionalDecodingResponseModifier<\(Output.self)>"
    }
}

// MARK: - Request extension
extension Request {

    /// Decodes the JSON response body into an optional `Decodable` type.
    ///
    /// Use this for endpoints that may return `204 No Content` or an empty body on success.
    /// When the body is empty the output is `nil`; when the body is non-empty it is decoded
    /// normally and throws on failure.
    ///
    /// ```swift
    /// var body: some Request<User?> {
    ///     Endpoint()
    ///         .baseURL(#url("https://api.example.com"))
    ///         .path {
    ///             "users"
    ///             userID
    ///         }
    ///         .decodeOptional(User.self)
    /// }
    /// ```
    ///
    /// - Parameter type: The `Decodable` type to decode the body into when present.
    /// - Returns: A modified request whose output is `ResponseContent?`.
    ///
    /// - SeeAlso: ``decode(_:)``, ``decodeVoid()``
    @inlinable
    public consuming func decodeOptional<ResponseContent: Decodable>(
        _ type: ResponseContent.Type
    ) -> some Request<ResponseContent?> {
        response(OptionalDecodingResponseModifier<ResponseContent>())
    }
}

// MARK: - Response modifier extension
extension ResponseModifier where Self.Output == Data {

    /// Chains optional JSON decoding onto a ``ResponseModifier`` chain.
    ///
    /// Returns `nil` for empty responses; decodes normally otherwise.
    ///
    /// - Parameter output: The `Decodable` type to decode the data into when present.
    /// - Returns: A ``ResponseModifier`` that decodes the upstream `Data` into `ResponseContent?`.
    @inlinable
    public func decodeOptional<ResponseContent: Decodable>(
        _ output: ResponseContent.Type
    ) -> some ResponseModifier<Input, ResponseContent?> {
        modifier(OptionalDecodingResponseModifier<ResponseContent>())
    }
}
