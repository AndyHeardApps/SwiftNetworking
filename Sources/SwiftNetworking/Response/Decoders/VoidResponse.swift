import Foundation

/// A ``ResponseModifier`` that discards the response body and produces `Void`.
///
/// Use ``Request/decodeVoid()`` rather than constructing this directly.
@usableFromInline
struct VoidResponse: ResponseModifier {

    // MARK: - Initializer
    @usableFromInline
    init() {}

    // MARK: - Modify
    @inlinable
    func modify(_ response: consuming Response<Data>) throws(SwiftNetworkingError) -> Response<Void> {
        response.map { _ in
            ()
        }
    }
}

// MARK: - Custom string convertible
extension VoidResponse: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "VoidResponse"
    }
}

// MARK: - Request extension
extension Request {

    /// Discards the response body and completes with `Void`.
    ///
    /// Use this for endpoints that return no meaningful body — such as `DELETE` or `PUT`
    /// operations that respond with `204 No Content`:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path {
    ///         "users"
    ///         userID
    ///     }
    ///     .method(.delete)
    ///     .decodeVoid()
    /// ```
    ///
    /// - Returns: A modified request whose output is `Void`.
    @inlinable
    public consuming func decodeVoid() -> some Request<Void> {
        response(VoidResponse())
    }
}
