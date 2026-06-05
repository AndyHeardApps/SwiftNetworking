import Foundation

/// A closure that signs or decorates a ``PreparedRequest`` before it is sent.
///
/// Receives the fully rendered request and returns a modified copy with credentials applied —
/// typically by setting an `Authorization` header. The closure is async and may throw a
/// ``SwiftNetworkingError`` if the credentials cannot be obtained.
///
/// - SeeAlso: ``RequestAuthentication``, ``AuthenticationProvider``
public typealias RequestAuthenticator =
    @Sendable (PreparedRequest) async throws(SwiftNetworkingError) -> PreparedRequest

/// Bundles a sign-on-first-attempt and a refresh-then-retry authenticator for a request.
///
/// ``authenticate`` is called before the first attempt. If the server responds with a 401
/// the ``AuthenticationModifier`` calls ``reauthenticate`` instead, giving the provider a
/// chance to refresh credentials before the request is retried.
///
/// - SeeAlso: ``RequestAuthenticator``, ``Request/authenticated(by:)``, ``AuthenticationProvider``
public struct RequestAuthentication: Sendable {

    // MARK: - Properties

    /// Called before the initial request attempt to apply credentials.
    public let authenticate: RequestAuthenticator

    /// Called when a 401 response is received; should refresh credentials before re-signing.
    public let reauthenticate: RequestAuthenticator

    // MARK: - Initializer

    /// Creates an authentication bundle with separate initial-auth and refresh closures.
    ///
    /// - Parameters:
    ///   - authenticate: Signs the request before the first attempt.
    ///   - reauthenticate: Called on a 401; should refresh credentials before re-signing.
    public init(
        authenticate: @escaping RequestAuthenticator,
        reauthenticate: @escaping RequestAuthenticator
    ) {
        self.authenticate = authenticate
        self.reauthenticate = reauthenticate
    }
}

// MARK: - Authentication preference
extension PreferenceValues {

    /// The authentication bundle attached to this request, if any.
    ///
    /// Set via ``Request/authenticated(by:)`` rather than writing this key path directly.
    @PreferenceEntry
    public var requestAuthentication: RequestAuthentication? = nil
}

// MARK: - Request extension
extension Request {

    /// Attaches an ``AuthenticationProvider`` to this request.
    ///
    /// The provider's `authenticate(_:)` method signs the request before the first attempt.
    /// On a 401 response, the ``AuthenticationModifier`` calls `refresh()` followed by
    /// `authenticate(_:)` before retrying. Authentication is enforced on the client side by
    /// ``AuthenticationModifier``.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("me")
    ///     .authenticated(by: oauthProvider)
    /// ```
    ///
    /// - Parameter provider: The provider responsible for signing requests and refreshing tokens.
    /// - Returns: A modified request with the authentication preference attached.
    ///
    /// - SeeAlso: ``AuthenticationProvider``, ``RequestAuthentication``
    @inlinable
    public consuming func authenticated<Provider: AuthenticationProvider>(
        by provider: Provider
    ) -> some Request<Output> {

        preference(
            \.requestAuthentication,
            value: RequestAuthentication(
                authenticate: { request throws(SwiftNetworkingError) in
                    try await provider.authenticate(request)
                },
                reauthenticate: { request throws(SwiftNetworkingError) in
                    try await provider.refresh()
                    return try await provider.authenticate(request)
                }
            )
        )
    }
}
