
/// The ``RequestModifier`` that sets the cache policy for a request.
///
/// Use ``Request/cachePolicy(_:)`` rather than constructing this directly.
@usableFromInline
struct CachePolicyModifier {

    // MARK: - Properties
    @usableFromInline let cachePolicy: CachePolicy

    // MARK: - Initializer
    @usableFromInline
    init(_ cachePolicy: CachePolicy) {
        self.cachePolicy = cachePolicy
    }
}

// MARK: - Custom string convertible
extension CachePolicyModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "CachePolicyModifier(\(cachePolicy))"
    }
}

// MARK: - Request
extension CachePolicyModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .cachePolicy(content.node, cachePolicy)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Sets the cache policy for this request, overriding any client-level default.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("static-data")
    ///     .cachePolicy(.returnCacheDataElseLoad)
    /// ```
    ///
    /// - Parameter cachePolicy: The caching behaviour to apply.
    /// - Returns: A modified request with the cache policy set.
    ///
    /// - SeeAlso: ``CachePolicy``, ``Client/cachePolicy(_:)``
    @inlinable
    public consuming func cachePolicy(_ cachePolicy: CachePolicy) -> some Request<Output> {
        modifier(CachePolicyModifier(cachePolicy))
    }
}
