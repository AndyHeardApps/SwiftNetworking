
/// The ``RequestModifier`` that sets the redirect policy for a request.
///
/// Use ``Request/redirects(_:)`` rather than constructing this directly.
@usableFromInline
struct RedirectPolicyModifier {

    // MARK: - Properties
    @usableFromInline let redirectPolicy: RedirectPolicy

    // MARK: - Initializer
    @usableFromInline
    init(_ redirectPolicy: RedirectPolicy) {
        self.redirectPolicy = redirectPolicy
    }
}

// MARK: - Custom string convertible
extension RedirectPolicyModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "RedirectPolicyModifier(\(redirectPolicy))"
    }
}

// MARK: - Request
extension RedirectPolicyModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .redirectPolicy(content.node, redirectPolicy)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Sets the redirect policy for this request.
    ///
    /// By default the underlying session follows redirects automatically. Use this
    /// modifier to prevent following, or to inspect the redirect before deciding:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("auth/login")
    ///     .method(.post)
    ///     .redirects(.dontFollow)
    /// ```
    ///
    /// - Parameter redirectPolicy: The policy governing how redirects are handled.
    /// - Returns: A modified request with the redirect policy set.
    ///
    /// - SeeAlso: ``RedirectPolicy``, ``Client/redirects(_:)``
    @inlinable
    public consuming func redirects(_ redirectPolicy: RedirectPolicy) -> some Request<Output> {
        modifier(RedirectPolicyModifier(redirectPolicy))
    }
}
