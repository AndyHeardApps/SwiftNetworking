import Foundation

/// An ``AuthenticationProvider`` that manages OAuth 2 bearer tokens with automatic refresh.
///
/// Tokens are persisted via a ``SecretStore`` (typically the Keychain) and refreshed
/// proactively when they approach expiry or reactively on a 401 response. Concurrent refresh
/// calls are coalesced — only one token exchange request is sent at a time.
///
/// Create a provider with a custom exchange closure and seed it with an initial token:
///
/// ```swift
/// let provider = OAuthAuthenticationProvider(
///     store: keychainStore,
///     key: "com.app.oauth-token",
///     exchange: { token in ... }
/// )
/// try await provider.store(initialToken)
///
/// let client = SessionClient(URLSessionNetworkSession())
///     .authenticated(by: provider)
/// ```
///
/// For standard OAuth 2 refresh-token flows use the convenience initializer that takes a
/// token URL and client credentials.
///
/// - SeeAlso: ``AuthenticationProvider``, ``OAuthToken``, ``SecretStore``
public actor OAuthAuthenticationProvider<Store: SecretStore>: AuthenticationProvider {

    // MARK: - Types

    /// A closure that exchanges a current ``OAuthToken`` for a refreshed one.
    public typealias Exchange =
        @Sendable (OAuthToken) async throws(SwiftNetworkingError) -> OAuthToken

    // MARK: - Properties
    private let store: Store
    private let key: String
    private let exchange: Exchange
    private var cached: OAuthToken?
    private var inFlight: Task<Result<OAuthToken, SwiftNetworkingError>, Never>?

    // MARK: - Initializers
    /// Creates a provider with a custom token-exchange closure.
    ///
    /// - Parameters:
    ///   - store: The secret store used to persist the token between app launches.
    ///   - key: The storage key used to identify this token in the store.
    ///   - exchange: A closure that accepts the current (expired) token and returns a refreshed one.
    public init(
        store: Store,
        key: String,
        exchange: @escaping Exchange
    ) {

        self.store = store
        self.key = key
        self.exchange = exchange
    }

    // MARK: - Seeding

    /// Persists a token for use by this provider.
    ///
    /// Call this after your app's initial OAuth authorisation flow to seed the first token.
    ///
    /// - Parameter token: The token to store.
    /// - Throws: ``SwiftNetworkingError`` if the store write fails.
    public func store(_ token: OAuthToken) throws(SwiftNetworkingError) {
        try persist(token)
    }

    /// Removes the stored token and clears the in-memory cache.
    ///
    /// Call this on sign-out to prevent stale credentials from being used.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the store removal fails.
    public func clear() throws(SwiftNetworkingError) {
        try store.removeData(forKey: key)
        cached = nil
    }

    // MARK: - AuthenticationProvider
    public func authenticate(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> PreparedRequest {

        guard var token = try currentToken() else {
            throw .invalidRequest("no stored credentials")
        }

        if
            token.isExpired,
            token.refreshToken != nil
        {
            token = try await performRefresh()
        }

        var modified = request
        modified.headers = (modified.headers ?? Headers())
            .appending(
                key: .authorization,
                value: Authorization.bearer(token: token.accessToken).headerValue
            )
        return modified
    }

    public func refresh() async throws(SwiftNetworkingError) {
        let _ = try await performRefresh()
    }
}

// MARK: - Token storage
extension OAuthAuthenticationProvider {

    private func currentToken() throws(SwiftNetworkingError) -> OAuthToken? {

        if let cached {
            return cached
        }

        guard let data = try store.data(forKey: key) else {
            return nil
        }

        let token: OAuthToken

        do {
            token = try JSONDecoder().decode(
                OAuthToken.self,
                from: data
            )
        } catch {
            throw .unknown(error)
        }

        cached = token
        return token
    }

    private func persist(_ token: OAuthToken) throws(SwiftNetworkingError) {

        let data: Data

        do {
            data = try JSONEncoder().encode(token)
        } catch {
            throw .unknown(error)
        }

        try store.setData(
            data,
            forKey: key
        )
        cached = token
    }
}

// MARK: - Coalesced refresh
extension OAuthAuthenticationProvider {

    private func performRefresh() async throws(SwiftNetworkingError) -> OAuthToken {

        if let inFlight {
            switch await inFlight.value {
            case let .success(token):
                return token
            case let .failure(error):
                throw error
            }
        }

        guard let token = try currentToken() else {
            throw .invalidRequest("no stored credentials")
        }

        guard token.refreshToken != nil else {
            throw .invalidRequest("no refresh token available")
        }

        let exchange = self.exchange
        let task = Task<Result<OAuthToken, SwiftNetworkingError>, Never> {
            do throws(SwiftNetworkingError) {
                return .success(try await exchange(token))
            } catch {
                return .failure(error)
            }
        }

        inFlight = task

        let result = await task.value
        inFlight = nil

        switch result {
        case let .success(newToken):
            try persist(newToken)
            return newToken
        case let .failure(error):
            throw error
        }
    }
}

// MARK: - Standard OAuth token endpoint
extension OAuthAuthenticationProvider {

    /// Creates a provider that refreshes tokens against a standard OAuth 2 token endpoint.
    ///
    /// This convenience initializer builds the exchange closure for you, posting a
    /// `grant_type=refresh_token` request to `tokenURL` and decoding the standard
    /// `access_token` / `refresh_token` / `expires_in` JSON response.
    ///
    /// ```swift
    /// let provider = OAuthAuthenticationProvider(
    ///     store: keychainStore,
    ///     key: "com.app.oauth-token",
    ///     client: SessionClient(URLSessionNetworkSession()),
    ///     tokenURL: #url("https://auth.example.com"),
    ///     clientID: "my-client-id"
    /// )
    /// ```
    ///
    /// - Parameters:
    ///   - store: The secret store used to persist the token.
    ///   - key: The storage key for this token in the store.
    ///   - client: A ``Client`` used to call the token endpoint during refresh.
    ///   - tokenURL: The base URL of the OAuth 2 token endpoint.
    ///   - clientID: Optional `client_id` parameter sent in the token request.
    ///   - clientSecret: Optional `client_secret` parameter sent in the token request.
    ///   - scope: Optional `scope` parameter sent in the token request.
    public init<RefreshClient: Client>(
        store: Store,
        key: String,
        client: RefreshClient,
        tokenURL: BaseURL,
        clientID: String? = nil,
        clientSecret: String? = nil,
        scope: String? = nil
    ) {

        self.init(
            store: store,
            key: key
        ) { token throws(SwiftNetworkingError) in
            guard let refreshToken = token.refreshToken else {
                throw .invalidRequest("no refresh token available")
            }

            var items: [Query.Item] = [
                Query.Item(
                    key: "grant_type",
                    values: ["refresh_token"]
                ),
                Query.Item(
                    key: "refresh_token",
                    values: [refreshToken]
                )
            ]

            if let clientID {
                items.append(Query.Item(
                    key: "client_id",
                    values: [clientID]
                ))
            }

            if let clientSecret {
                items.append(Query.Item(
                    key: "client_secret",
                    values: [clientSecret]
                ))
            }

            if let scope {
                items.append(Query.Item(
                    key: "scope",
                    values: [scope]
                ))
            }

            let response = try await client.send(
                Endpoint(tokenURL)
                    .method(.post)
                    .body(FormURLEncoded(Query(items)))
                    .decode(TokenResponse.self)
            )
            return response.content.token(refreshingFrom: token)
        }
    }
}

// MARK: - Wire response
private struct TokenResponse: Decodable {

    let accessToken: String
    let refreshToken: String?
    let expiresIn: Double?

    enum CodingKeys: String, CodingKey {

        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
    }

    func token(refreshingFrom previous: OAuthToken) -> OAuthToken {

        OAuthToken(
            accessToken: accessToken,
            refreshToken: refreshToken ?? previous.refreshToken,
            expiresAt: expiresIn.map { Date(timeIntervalSinceNow: $0) }
        )
    }
}
