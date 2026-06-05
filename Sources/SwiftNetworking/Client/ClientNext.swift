import Foundation

/// The continuation a ``ClientModifier`` calls to forward a request to the next pipeline layer.
///
/// Within ``ClientModifier/intercept(_:next:)``, call this value to pass the request along.
/// You can modify the request before forwarding, inspect or transform the response after,
/// or throw to short-circuit without sending.
///
/// ```swift
/// func intercept<Content: TransportBody>(
///     _ request: PreparedRequest,
///     next: ClientNext<Content>
/// ) async throws(SwiftNetworkingError) -> Response<Content> {
///     var signed = request
///     signed.headers.authorization = .bearer(token)
///     return try await next(signed)
/// }
/// ```
///
/// - SeeAlso: ``ClientModifier``
public struct ClientNext<Content> {

    // MARK: - Properties
    @usableFromInline
    let run: (PreparedRequest) async throws(SwiftNetworkingError) -> Response<Content>

    // MARK: - Initializer
    @usableFromInline
    init(
        _ run: @escaping (PreparedRequest) async throws(SwiftNetworkingError) -> Response<Content>
    ) {
        self.run = run
    }

    // MARK: - Invocation
    /// Forwards the request to the next layer in the client pipeline.
    ///
    /// - Parameter request: The (optionally modified) outgoing request.
    /// - Returns: The response from the next layer.
    /// - Throws: ``SwiftNetworkingError`` if the next layer fails.
    @inlinable
    public func callAsFunction(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<Content> {
        try await run(request)
    }
}
