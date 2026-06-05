import Foundation

typealias ResponseErrorMapper = @Sendable (Response<Data>, JSONDecoder) -> SwiftNetworkingError?

// MARK: - Error-decoding config entry
extension ConfigurationValues {

    @ConfigEntry
    var errorDecoder: ResponseErrorMapper? = nil

    func mapErrorResponse(_ response: Response<Data>) -> SwiftNetworkingError? {

        guard
            !response.statusCode.isSuccess,
            let decode = errorDecoder
        else {
            return nil
        }

        return decode(
            response,
            jsonDecoder
        ) ?? .unexpectedStatusCode(response.statusCode)
    }
}

// MARK: - DSL
extension Client {

    /// Configures this client to decode typed server errors from non-success responses.
    ///
    /// When a response has a non-2xx status code, the body is decoded as `ErrorBody` and
    /// thrown as a ``SwiftNetworkingError/server(_:_:)`` error. If decoding fails the raw
    /// status code is thrown as ``SwiftNetworkingError/unexpectedStatusCode(_:)``.
    ///
    /// ```swift
    /// struct APIError: Error, Decodable {
    ///     let message: String
    ///     let code: Int
    /// }
    ///
    /// let client = SessionClient(URLSessionNetworkSession())
    ///     .baseURL(#url("https://api.example.com"))
    ///     .decodingError(APIError.self)
    /// ```
    ///
    /// - Parameters:
    ///   - type: The `Decodable & Error` type to decode error responses into.
    ///   - decoder: A custom `JSONDecoder` to use for error bodies. Defaults to the client's
    ///     ``ConfigurationValues/jsonDecoder``.
    /// - Returns: A client that decodes typed errors from non-success responses.
    public func decodingError<ErrorBody: Error & Decodable>(
        _ type: ErrorBody.Type,
        decoder: JSONDecoder? = nil
    ) -> some Client {

        configuration(\.errorDecoder) { response, configured in
            guard
                let decoded = try? (decoder ?? configured).decode(ErrorBody.self, from: response.content)
            else {
                return nil
            }

            return .server(response.statusCode, decoded)
        }
    }
}
