
/// The ``RequestModifier`` that merges headers into a request.
///
/// Use ``Request/headers(_:)-3e7p1`` rather than constructing this directly.
@usableFromInline
struct HeaderModifier {

    // MARK: - Properties
    @usableFromInline let headers: Headers

    // MARK: - Initializers
    @usableFromInline
    init(_ headers: Headers) {
        self.headers = headers
    }

    @usableFromInline
    init(_ headers: some HeaderRepresentable) {
        self.headers = Headers(headers.headers)
    }
}

// MARK: - Custom string convertible
extension HeaderModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "HeaderModifier(\(headers))"
    }
}

// MARK: - Request
extension HeaderModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .headers(content.node, headers)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Merges headers into this request using a ``HeaderBuilder`` closure.
    ///
    /// Headers are merged with any headers set by the ``Client`` or earlier modifiers —
    /// request-level headers take precedence when keys overlap. Use this form when
    /// building headers from typed helpers:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .headers {
    ///         Headers()
    ///             .contentType(.json)
    ///             .accept(.json)
    ///     }
    /// ```
    ///
    /// - Parameter headers: A result builder that produces the headers to merge.
    /// - Returns: A modified request with the headers merged in.
    @inlinable
    public consuming func headers(@HeaderBuilder _ headers: () -> Headers) -> some Request<Output> {
        modifier(HeaderModifier(headers()))
    }

    /// Merges headers from any ``HeaderRepresentable`` into this request.
    ///
    /// Accepts ``Headers``, ``Headers/Header``, a dictionary, or any custom
    /// `HeaderRepresentable` type.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .headers(["X-App-Version": "2.0"])
    /// ```
    ///
    /// - Parameter headers: The headers to merge.
    /// - Returns: A modified request with the headers merged in.
    ///
    /// - SeeAlso: ``HeaderRepresentable``, ``Headers``
    @inlinable
    public consuming func headers(_ headers: some HeaderRepresentable) -> some Request<Output> {
        modifier(HeaderModifier(headers))
    }
}
