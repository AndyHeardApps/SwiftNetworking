
/// The ``RequestModifier`` that merges query parameters into a request.
///
/// Use ``Request/query(_:)-3i0xs`` rather than constructing this directly.
@usableFromInline
struct QueryModifier {

    // MARK: - Properties
    @usableFromInline let query: Query

    // MARK: - Initializers
    @usableFromInline
    init(_ query: Query) {
        self.query = query
    }

    @usableFromInline
    init(_ query: some QueryRepresentable) {
        self.query = Query(query.queryItems)
    }
}

// MARK: - Custom string convertible
extension QueryModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "QueryModifier(\(query))"
    }
}

// MARK: - Request
extension QueryModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .query(content.node, query)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Merges query parameters using a ``QueryBuilder`` closure.
    ///
    /// Parameters are merged with any query set by the ``Client`` or earlier modifiers —
    /// request-level values for shared keys are appended. Use this form when building
    /// parameters from typed ``Query/Item`` helpers:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("search")
    ///     .query {
    ///         Query.Item.string(key: "q", value: searchTerm)
    ///         Query.Item.int(key: "page", value: page)
    ///     }
    /// ```
    ///
    /// - Parameter query: A result builder that produces the query parameters.
    /// - Returns: A modified request with the parameters merged.
    @inlinable
    public consuming func query(@QueryBuilder _ query: () -> Query) -> some Request<Output> {
        modifier(QueryModifier(query()))
    }

    /// Merges query parameters from any ``QueryRepresentable`` into this request.
    ///
    /// Accepts ``Query``, ``Query/Item``, a dictionary, a string literal, or any
    /// custom `QueryRepresentable` type.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .query(["page": 1, "per_page": 20])
    /// ```
    ///
    /// - Parameter query: The parameters to merge.
    /// - Returns: A modified request with the parameters merged.
    ///
    /// - SeeAlso: ``QueryRepresentable``, ``Query``
    @inlinable
    public consuming func query(_ query: some QueryRepresentable) -> some Request<Output> {
        modifier(QueryModifier(query))
    }
}
