import Foundation

/// A `Sendable` interceptor that wraps every request/response cycle through a ``Client``.
///
/// Implement this protocol to add cross-cutting behaviour — logging, retry, authentication,
/// or metrics — that applies to every request sent through the client. Apply with
/// ``Client/modifier(_:)``:
///
/// ```swift
/// struct TimingModifier: ClientModifier {
///     func intercept<Content: TransportBody>(
///         _ request: PreparedRequest,
///         next: ClientNext<Content>
///     ) async throws(SwiftNetworkingError) -> Response<Content> {
///         let start = ContinuousClock.now
///         defer { print("Elapsed:", ContinuousClock.now - start) }
///         return try await next(request)
///     }
/// }
///
/// let client = SessionClient(URLSessionNetworkSession())
///     .modifier(TimingModifier())
/// ```
///
/// - SeeAlso: ``ClientNext``, ``ModifiedClient``, ``Client/modifier(_:)``
public protocol ClientModifier: Sendable {

    // MARK: - Functions

    /// Intercepts a request and either forwards it via `next` or short-circuits with a response.
    ///
    /// - Parameters:
    ///   - request: The fully prepared outgoing request.
    ///   - next: The continuation to call to forward the request to the next layer.
    /// - Returns: The response to return to the caller.
    /// - Throws: ``SwiftNetworkingError`` to fail the request without sending.
    func intercept<Content: TransportBody>(
        _ request: PreparedRequest,
        next: ClientNext<Content>
    ) async throws(SwiftNetworkingError) -> Response<Content>
}

// MARK: - Composition
extension Client {

    /// Wraps this client with a ``ClientModifier`` interceptor.
    ///
    /// Each call to `modifier(_:)` adds one layer to the interceptor stack. Modifiers are
    /// applied in the order they are added — the first modifier added is the outermost layer.
    ///
    /// - Parameter modifier: The interceptor to add.
    /// - Returns: A ``ModifiedClient`` that routes all requests through `modifier`.
    ///
    /// - SeeAlso: ``ClientModifier``, ``ModifiedClient``
    public func modifier<Modifier: ClientModifier>(
        _ modifier: Modifier
    ) -> some Client {

        ModifiedClient(
            upstream: self,
            modifier: modifier
        )
    }
}
