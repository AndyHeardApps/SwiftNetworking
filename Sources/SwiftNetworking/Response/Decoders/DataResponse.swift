import Foundation

/// A ``ResponseModifier`` that returns the raw response `Data` without transformation.
///
/// `DataResponse` is the identity modifier for response bodies. Use it as the starting
/// point for a ``ResponseModifier`` chain when you need to compose assertions or
/// transformations before decoding, or when your code needs the raw bytes directly:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path("file")
///     .response(.data.assertSuccess())
/// ```
///
/// Access it via the static ``data`` property rather than constructing it directly.
///
/// - SeeAlso: ``ResponseModifier/data``, ``DecodingResponseModifier``
public struct DataResponse: ResponseModifier {

    // MARK: - Initializer
    @usableFromInline
    init() {}

    // MARK: - Modify
    @inlinable
    public func modify(_ response: consuming Response<Data>) throws(SwiftNetworkingError) -> Response<Data> {
        response
    }
}

// MARK: - Custom string convertible
extension DataResponse: CustomStringConvertible {

    public var description: String {
        "DataResponse"
    }
}

// MARK: - Response modifier extension
extension ResponseModifier where Self == DataResponse {

    /// The raw-data response modifier.
    ///
    /// Use as the starting point for a modifier chain or to retrieve the raw body bytes
    /// without decoding:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("export")
    ///     .response(.data)
    /// ```
    ///
    /// - SeeAlso: ``DataResponse``
    @inlinable
    public static var data: Self {
        DataResponse()
    }
}
