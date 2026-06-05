
/// The ``RequestModifier`` that sets or replaces a request's base URL.
///
/// Use ``Request/baseURL(_:)`` rather than constructing this directly.
@usableFromInline
struct BaseURLModifier {

    // MARK: - Properties
    @usableFromInline let baseURL: BaseURL?

    // MARK: - Initializer
    @usableFromInline
    init(_ baseURL: BaseURL?) {
        self.baseURL = baseURL
    }
}

// MARK: - Custom string convertible
extension BaseURLModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "BaseURLModifier(\(baseURL?.description ?? "nil"))"
    }
}

// MARK: - Request
extension BaseURLModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .baseURL(content.node, baseURL)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Sets the base URL for this request.
    ///
    /// Overrides any base URL inherited from the ``Client``. Pass `nil` to
    /// explicitly clear a previously set base URL (unusual — most requests should
    /// rely on the client's base URL rather than setting it per-request).
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("users")
    ///     .method(.get)
    /// ```
    ///
    /// - Parameter baseURL: The base URL, or `nil` to clear it.
    /// - Returns: A modified request with the base URL set.
    ///
    /// - SeeAlso: ``Client/baseURL(_:)``
    @inlinable
    public consuming func baseURL(_ baseURL: BaseURL? = nil) -> some Request<Output> {
        modifier(BaseURLModifier(baseURL))
    }
}
