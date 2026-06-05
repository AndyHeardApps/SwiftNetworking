import Foundation

/// A ``ResponseModifier`` that runs a side-effect closure without changing the response.
///
/// Use ``ResponseModifier/peek(_:)`` rather than constructing this directly.
@usableFromInline
struct PeekResponseModifier<Content>: ResponseModifier {

    // MARK: - Properties
    @usableFromInline let body: (borrowing Response<Content>) -> Void

    // MARK: - Initializer
    @usableFromInline
    init(_ body: @escaping (borrowing Response<Content>) -> Void) {
        self.body = body
    }

    // MARK: - Modify
    @inlinable
    func modify(_ response: consuming Response<Content>) throws(SwiftNetworkingError) -> Response<Content> {
        body(response)
        return response
    }
}

// MARK: - Custom string convertible
extension PeekResponseModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "PeekResponseModifier(<closure>)"
    }
}

// MARK: - Response modifier extension
extension ResponseModifier {

    /// Observes the decoded response without changing its value.
    ///
    /// Use this to inspect or log the response at any point in a modifier chain without
    /// interrupting the pipeline. The closure receives the response by borrow so it can
    /// read but not consume the value.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path {
    ///         "users"
    ///         userID
    ///     }
    ///     .response(
    ///         .data
    ///             .decode(User.self)
    ///             .peek { print("Fetched user:", $0.content) }
    ///     )
    /// ```
    ///
    /// - Parameter body: A closure that receives the current response by borrow.
    /// - Returns: A ``ResponseModifier`` that passes the response through unchanged.
    @inlinable
    public func peek(
        _ body: @escaping (borrowing Response<Output>) -> Void
    ) -> some ResponseModifier<Input, Output> {
        modifier(PeekResponseModifier(body))
    }
}
