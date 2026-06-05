import Foundation

struct AuthenticationModifier<Provider: AuthenticationProvider>: ClientModifier {

    // MARK: - Properties
    let provider: Provider

    // MARK: - ClientModifier
    func intercept<Content: TransportBody>(
        _ request: PreparedRequest,
        next: ClientNext<Content>
    ) async throws(SwiftNetworkingError) -> Response<Content> {

        let authenticated = try await provider.authenticate(request)
        let response = try await next(authenticated)

        guard response.statusCode == .unauthorized else {
            return response
        }

        try await provider.refresh()
        let reauthenticated = try await provider.authenticate(request)
        return try await next(reauthenticated)
    }
}

// MARK: - DSL
extension Client {

    /// Adds an ``AuthenticationProvider`` to all requests sent through this client.
    ///
    /// The provider signs every request before it is sent. On a 401 response it calls
    /// `refresh()` followed by `authenticate(_:)` before one automatic retry:
    ///
    /// ```swift
    /// let client = SessionClient(URLSessionNetworkSession())
    ///     .baseURL(#url("https://api.example.com"))
    ///     .authenticated(by: oauthProvider)
    /// ```
    ///
    /// To authenticate individual requests instead of the whole client, use
    /// ``Request/authenticated(by:)`` on the request itself.
    ///
    /// - Parameter provider: The provider responsible for signing and refreshing credentials.
    /// - Returns: A client that authenticates all requests with `provider`.
    ///
    /// - SeeAlso: ``AuthenticationProvider``, ``Request/authenticated(by:)``
    public func authenticated<Provider: AuthenticationProvider>(
        by provider: Provider
    ) -> some Client {
        modifier(AuthenticationModifier(provider: provider))
    }
}
