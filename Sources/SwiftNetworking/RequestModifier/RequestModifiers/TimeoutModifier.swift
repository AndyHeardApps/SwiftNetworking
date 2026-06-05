
/// The ``RequestModifier`` that sets the request timeout interval.
///
/// Use ``Request/timeout(_:)`` rather than constructing this directly.
@usableFromInline
struct TimeoutModifier {

    // MARK: - Properties
    @usableFromInline let timeout: Duration

    // MARK: - Initializer
    @usableFromInline
    init(_ timeout: Duration) {
        self.timeout = timeout
    }
}

// MARK: - Custom string convertible
extension TimeoutModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "TimeoutModifier(\(timeout))"
    }
}

// MARK: - Request
extension TimeoutModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .timeout(content.node, timeout)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Sets the request timeout — the time allowed to establish a connection and receive
    /// the first byte of the response.
    ///
    /// Overrides any timeout set on the ``Client``. If no timeout is set on either the
    /// request or the client, the system default applies (60 seconds for most URLSession
    /// configurations).
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("slow-endpoint")
    ///     .timeout(.seconds(30))
    /// ```
    ///
    /// - Parameter timeout: The maximum duration to wait for a response.
    /// - Returns: A modified request with the timeout set.
    ///
    /// - SeeAlso: ``Request/resourceTimeout(_:)``, ``Client/timeout(_:)``
    @inlinable
    public consuming func timeout(_ timeout: Duration) -> some Request<Output> {
        modifier(TimeoutModifier(timeout))
    }
}
