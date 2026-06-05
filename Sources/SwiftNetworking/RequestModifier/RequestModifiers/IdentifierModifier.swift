
/// The ``RequestModifier`` that labels a request with a custom string identifier.
///
/// Use ``Request/id(_:)`` rather than constructing this directly.
@usableFromInline
struct IdentifierModifier {

    // MARK: - Properties
    @usableFromInline let id: String

    // MARK: - Initializer
    @usableFromInline
    init(_ id: String) {
        self.id = id
    }
}

// MARK: - Custom string convertible
extension IdentifierModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "IdentifierModifier(\(id))"
    }
}

// MARK: - Request
extension IdentifierModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .identifier(content.node, id)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Attaches a custom identifier to this request.
    ///
    /// Identifiers appear in log output produced by ``LoggingModifier`` and can be used to
    /// distinguish requests in multi-step flows. The label is stored in the rendered
    /// ``PreparedRequest`` and flows through to any logging or tracing middleware on the client.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path {
    ///         "users"
    ///         userId
    ///     }
    ///     .id("fetch-user")
    /// ```
    ///
    /// - Parameter id: A human-readable label for this request.
    /// - Returns: A modified request tagged with the identifier.
    @inlinable
    public consuming func id(_ id: String) -> some Request<Output> {
        modifier(IdentifierModifier(id))
    }
}
