
/// The ``RequestModifier`` that appends path components to a request.
///
/// Use ``Request/path(_:)-9mhj2`` rather than constructing this directly.
@usableFromInline
struct PathModifier {

    // MARK: - Properties
    @usableFromInline let path: Path

    // MARK: - Initializers
    @usableFromInline
    init(_ path: Path) {
        self.path = path
    }

    @usableFromInline
    init(_ path: some PathRepresentable) {
        self.path = Path(path.pathComponents)
    }
}

// MARK: - Custom string convertible
extension PathModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "PathModifier(\(path))"
    }
}

// MARK: - Request
extension PathModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .path(content.node, path)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Appends path components using a ``PathBuilder`` closure.
    ///
    /// Components are appended to any path already set by the base URL or a previous
    /// `.path(...)` modifier. Use this form when the path is built from multiple
    /// segments or conditional expressions:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path {
    ///         "users"
    ///         userId
    ///         "posts"
    ///     }
    /// ```
    ///
    /// - Parameter path: A result builder that produces the path to append.
    /// - Returns: A modified request with the path appended.
    @inlinable
    public consuming func path(@PathBuilder _ path: () -> Path) -> some Request<Output> {
        modifier(PathModifier(path()))
    }

    /// Appends path components from any ``PathRepresentable``.
    ///
    /// Accepts `String`, `[String]`, ``Path``, or any custom `PathRepresentable` type.
    /// Multiple `.path(_:)` calls accumulate, so you can build up the path incrementally.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("users")
    ///     .path(userId)
    /// ```
    ///
    /// - Parameter path: The path to append.
    /// - Returns: A modified request with the path appended.
    ///
    /// - SeeAlso: ``PathRepresentable``, ``Path``
    @inlinable
    public consuming func path(_ path: some PathRepresentable) -> some Request<Output> {
        modifier(PathModifier(path))
    }
}
