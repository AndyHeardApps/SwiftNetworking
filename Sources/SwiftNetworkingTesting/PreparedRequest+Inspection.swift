import Foundation
import SwiftNetworking

// MARK: - Field readers
extension PreparedRequest {

    /// The bearer token extracted from the `Authorization: Bearer <token>` header, if present.
    public var bearerToken: String? {

        guard let value = headerValue(.authorization), value.hasPrefix("Bearer ") else {
            return nil
        }
        return String(value.dropFirst("Bearer ".count))
    }

    /// Returns the first value for the given header key, or `nil` if the header is absent.
    ///
    /// - Parameter key: The header key to look up.
    public func headerValue(_ key: Headers.Key) -> String? {
        headers?.values(forKey: key)?.values.first
    }

    /// Returns the first value for the query parameter with the given name, or `nil` if absent.
    ///
    /// - Parameter name: The query parameter name to look up.
    public func queryValue(_ name: String) -> String? {
        query?.item(withKey: name)?.values?.first
    }

    /// The raw body bytes from an inline or upload-data body.
    ///
    /// Returns `nil` for file-based upload bodies and for requests with no body.
    public var bodyData: Data? {

        switch body {
        case let .inline(data):
            return data
        case let .upload(.data(data)):
            return data
        case .upload(.file), .none:
            return nil
        }
    }

    /// JSON-decodes the request body as the given `Decodable` type.
    ///
    /// - Parameters:
    ///   - type: The type to decode the body into.
    ///   - decoder: The decoder to use. Defaults to `JSONDecoder()`.
    /// - Returns: The decoded value.
    /// - Throws: `DecodingFailure.missingBody` if the request has no inline body data.
    public func decodedBody<Value: Decodable>(
        _ type: Value.Type,
        decoder: JSONDecoder = JSONDecoder()
    ) throws -> Value {

        guard let bodyData else {
            throw DecodingFailure.missingBody
        }
        return try decoder.decode(Value.self, from: bodyData)
    }
}

// MARK: - Decoding failure
extension PreparedRequest {

    /// Errors thrown by ``decodedBody(_:decoder:)``.
    public enum DecodingFailure: Error {

        // MARK: - Cases

        /// The request had no inline body data to decode.
        case missingBody
    }
}
