
/// The ``RequestModifier`` that sets the resource timeout interval.
///
/// Use ``Request/resourceTimeout(_:)`` rather than constructing this directly.
@usableFromInline
struct ResourceTimeoutModifier {

    // MARK: - Properties
    @usableFromInline let resourceTimeout: Duration

    // MARK: - Initializer
    @usableFromInline
    init(_ resourceTimeout: Duration) {
        self.resourceTimeout = resourceTimeout
    }
}

// MARK: - Custom string convertible
extension ResourceTimeoutModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "ResourceTimeoutModifier(\(resourceTimeout))"
    }
}

// MARK: - Request
extension ResourceTimeoutModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(
            .resourceTimeout(content.node, resourceTimeout)
        )
    }
}

// MARK: - Request extension
extension Request {

    /// Sets the resource timeout — the maximum duration allowed for the entire transfer
    /// to complete.
    ///
    /// The resource timeout is distinct from the request timeout (``Request/timeout(_:)``):
    /// the request timeout governs connection and first-byte time, while the resource timeout
    /// governs the whole download or upload. Use it for operations where you know the transfer
    /// can take a long time but still need a hard upper bound.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("export")
    ///     .timeout(.seconds(10))
    ///     .resourceTimeout(.seconds(120))
    /// ```
    ///
    /// - Parameter resourceTimeout: The maximum duration for the complete transfer.
    /// - Returns: A modified request with the resource timeout set.
    ///
    /// - SeeAlso: ``Request/timeout(_:)``, ``Client/resourceTimeout(_:)``
    @inlinable
    public consuming func resourceTimeout(_ resourceTimeout: Duration) -> some Request<Output> {
        modifier(ResourceTimeoutModifier(resourceTimeout))
    }
}
