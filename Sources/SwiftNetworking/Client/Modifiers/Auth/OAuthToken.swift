import Foundation

/// An OAuth 2 token with an access token, optional refresh token, and expiry date.
///
/// Used by ``OAuthAuthenticationProvider`` to sign requests and detect when a refresh is needed.
/// Seed the provider with an initial token using ``OAuthAuthenticationProvider/store(_:)``.
///
/// - SeeAlso: ``OAuthAuthenticationProvider``
public struct OAuthToken: Codable, Sendable, Hashable {

    // MARK: - Properties

    /// The bearer token sent in the `Authorization` header.
    public var accessToken: String

    /// The token used to obtain a new access token when the current one expires.
    public var refreshToken: String?

    /// The date after which the access token is considered expired.
    ///
    /// `nil` means the token does not expire.
    public var expiresAt: Date?

    // MARK: - Initializer

    /// Creates an OAuth token.
    ///
    /// - Parameters:
    ///   - accessToken: The bearer token value.
    ///   - refreshToken: An optional token for obtaining a refreshed access token.
    ///   - expiresAt: The expiry date, or `nil` if the token does not expire.
    public init(
        accessToken: String,
        refreshToken: String? = nil,
        expiresAt: Date? = nil
    ) {

        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }

    // MARK: - Derived
    /// Returns `true` when the access token expires within the next 30 seconds.
    ///
    /// ``OAuthAuthenticationProvider`` checks this before signing a request and proactively
    /// refreshes when it returns `true`.
    public var isExpired: Bool {

        guard let expiresAt else {
            return false
        }

        return expiresAt.timeIntervalSinceNow <= 30
    }
}
