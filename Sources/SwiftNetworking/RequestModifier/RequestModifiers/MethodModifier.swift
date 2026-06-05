
/// The ``RequestModifier`` that sets the HTTP method.
///
/// Use ``Request/method(_:)`` rather than constructing this directly.
@usableFromInline
struct MethodModifier {

    // MARK: - Properties
    @usableFromInline let method: Method

    // MARK: - Initializer
    @usableFromInline
    init(_ method: Method) {
        self.method = method
    }
}

// MARK: - Custom string convertible
extension MethodModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "MethodModifier(\(method))"
    }
}

// MARK: - Request
extension MethodModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .method(content.node, method)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Sets the HTTP method for this request.
    ///
    /// The default method is `GET` when no modifier is applied.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("users")
    ///     .method(.post)
    ///     .body(newUser)
    /// ```
    ///
    /// - Parameter method: The HTTP method to use.
    /// - Returns: A modified request with the method set.
    ///
    /// - SeeAlso: ``Method``
    @inlinable
    public consuming func method(_ method: Method) -> some Request<Output> {
        modifier(MethodModifier(method))
    }
}
