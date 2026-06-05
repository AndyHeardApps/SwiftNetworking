import Foundation

/// A `Sendable` type that signs outgoing requests and refreshes credentials on 401 responses.
///
/// Conform to this protocol to implement a custom authentication scheme. The library ships
/// ``OAuthAuthenticationProvider`` for OAuth 2 bearer tokens. Apply a provider with either
/// ``Client/authenticated(by:)`` (client-wide) or ``Request/authenticated(by:)`` (per-request):
///
/// ```swift
/// let client = SessionClient(URLSessionNetworkSession())
///     .authenticated(by: oauthProvider)
/// ```
///
/// - SeeAlso: ``OAuthAuthenticationProvider``, ``Client/authenticated(by:)``,
///   ``Request/authenticated(by:)``
public protocol AuthenticationProvider: Sendable {

    // MARK: - Functions

    /// Signs the request with credentials — typically by setting an `Authorization` header.
    ///
    /// Called before the first attempt. May be called again after ``refresh()`` on a 401.
    ///
    /// - Parameter request: The fully prepared outgoing request.
    /// - Returns: A modified copy of the request with credentials applied.
    /// - Throws: ``SwiftNetworkingError`` if credentials cannot be obtained.
    func authenticate(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> PreparedRequest

    /// Refreshes stored credentials.
    ///
    /// Called when a 401 response is received. After this returns the authentication
    /// system calls ``authenticate(_:)`` again before retrying the request.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the refresh fails.
    func refresh() async throws(SwiftNetworkingError)
}
