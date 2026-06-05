import Foundation

/// The unified error type thrown throughout SwiftNetworking.
///
/// Every throwing function in the library uses `throws(SwiftNetworkingError)`, so you can
/// match on specific cases without needing `as?` casts:
///
/// ```swift
/// do {
///     let user = try await client.send(GetUser(id: 42))
/// } catch .unexpectedStatusCode(let code) where code == .notFound {
///     // 404 handling
/// } catch .cancelled {
///     // task was cancelled
/// } catch {
///     // all other errors
/// }
/// ```
///
/// Use ``isCancellation`` to check whether any error variant represents a cancelled operation.
public enum SwiftNetworkingError: Error {

    // MARK: - Cases

    /// An error that does not fit any other category.
    case unknown(any Error)

    /// An error from the transport layer (e.g. a `URLError`).
    case transport(any Error)

    /// An error that occurred while encoding a request body.
    case encoding(EncodingError)

    /// An error that occurred while decoding a response body.
    case decoding(DecodingError)

    /// The response status code was outside the expected range.
    case unexpectedStatusCode(StatusCode)

    /// The server returned an error status code along with a decoded error body.
    case server(StatusCode, any Error)

    /// The request was malformed and could not be sent (e.g. missing base URL).
    case invalidRequest(String)

    /// The requested operation is not supported by this configuration.
    case unsupportedOperation(String)

    /// The operation was cancelled.
    case cancelled

    /// A file system or I/O error.
    case io(any Error)
}

// MARK: - Derived
extension SwiftNetworkingError {

    /// `true` when this error represents a cancelled operation.
    ///
    /// Handles `.cancelled` as well as transport-layer `URLError(.cancelled)` and
    /// Swift `CancellationError` wrapped in `.transport` or `.unknown`.
    public var isCancellation: Bool {

        switch self {
        case .cancelled:
            return true
        case let .transport(error), let .unknown(error):
            if error is CancellationError {
                return true
            }

            if let urlError = error as? URLError {
                return urlError.code == .cancelled
            }

            return false
        default:
            return false
        }
    }
}

// MARK: - Custom string convertible
extension SwiftNetworkingError: CustomStringConvertible {

    public var description: String {

        switch self {
        case let .unknown(error):
            "unknown(\(error))"
        case let .transport(error):
            "transport(\(error))"
        case let .encoding(error):
            "encoding(\(error))"
        case let .decoding(error):
            "decoding(\(error))"
        case let .unexpectedStatusCode(statusCode):
            "unexpectedStatusCode(\(statusCode))"
        case let .server(statusCode, error):
            "server(\(statusCode), \(error))"
        case let .invalidRequest(message):
            "invalidRequest(\(message))"
        case let .unsupportedOperation(message):
            "unsupportedOperation(\(message))"
        case .cancelled:
            "cancelled"
        case let .io(error):
            "io(\(error))"
        }
    }
}

// MARK: - Encoding error
extension SwiftNetworkingError {

    /// Detailed failure reasons for ``SwiftNetworkingError/encoding(_:)``.
    public enum EncodingError: Error {

        // MARK: Cases

        /// The value could not be serialised to a valid JSON object.
        case invalidJSONObject(String)

        /// `JSONSerialization` threw an error during serialisation.
        case jsonSerializationFailed(String, any Error)

        /// `Encodable` encoding threw a Swift `EncodingError`.
        case swiftEncodingError(Swift.EncodingError)

        /// A file body could not be read from disk.
        case fileReadFailed(URL, any Error)
    }
}

// MARK: - Encoding error custom string convertible
extension SwiftNetworkingError.EncodingError: CustomStringConvertible {

    public var description: String {

        switch self {
        case let .invalidJSONObject(value):
            "invalidJSONObject(\(value))"
        case let .jsonSerializationFailed(value, error):
            "jsonSerializationFailed(\(value), \(error))"
        case let .swiftEncodingError(error):
            "swiftEncodingError(\(error))"
        case let .fileReadFailed(url, error):
            "fileReadFailed(\(url.absoluteString), \(error))"
        }
    }
}

// MARK: - Decoding error
extension SwiftNetworkingError {

    /// Detailed failure reasons for ``SwiftNetworkingError/decoding(_:)``.
    public enum DecodingError: Error {

        // MARK: Cases

        /// `Decodable` decoding threw a Swift `DecodingError`.
        case swiftDecodingError(Swift.DecodingError)

        /// The response body could not be interpreted with the given string encoding.
        case invalidStringEncoding(String.Encoding)

        /// The response body was empty for a request that expected content.
        ///
        /// Use ``Request/decodeOptional(_:)`` or ``Request/decodeVoid()`` for endpoints that
        /// may return an empty body.
        case noContent(StatusCode)
    }
}

// MARK: - Decoding error custom string convertible
extension SwiftNetworkingError.DecodingError: CustomStringConvertible {

    public var description: String {

        switch self {
        case let .swiftDecodingError(error):
            "swiftDecodingError(\(error))"
        case let .invalidStringEncoding(encoding):
            "invalidStringEncoding(\(encoding))"
        case let .noContent(statusCode):
            "noContent(\(statusCode)) — the response body was empty; use decodeOptional or decodeVoid"
        }
    }
}
