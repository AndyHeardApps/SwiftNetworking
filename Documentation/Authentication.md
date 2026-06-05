# Authentication

[← Back to README](../README.md)

---

## Per-request authentication

Mark individual requests as requiring authentication with `.authenticated(by:)` on the request side:

```swift
struct GetProfile: Request {
    var body: some Request<Profile> {
        Endpoint()
            .path("me")
            .decode(Profile.self)
            .authenticated(by: MyAuthProvider())
    }
}
```

Or apply authentication at the client level so every request is authenticated automatically:

```swift
let client = SessionClient(URLSessionNetworkSession())
    .baseURL(#url("https://api.example.com"))
    .authenticated(by: MyAuthProvider())
```

---

## Custom `AuthenticationProvider`

Implement `AuthenticationProvider` to attach credentials to outgoing requests and refresh them when needed.

```swift
struct APIKeyProvider: AuthenticationProvider {
    let key: String

    func authenticate(
        _ request: PreparedRequest
    ) throws(SwiftNetworkingError) -> PreparedRequest {
        var authenticated = request
        authenticated.headers = (authenticated.headers ?? Headers())
            .appending(key: .init("X-API-Key"), value: key)
        return authenticated
    }

    func refresh() async throws(SwiftNetworkingError) {
        // No refresh needed for static API keys
    }
}
```

---

## OAuth 2.0 with `OAuthAuthenticationProvider`

`OAuthAuthenticationProvider` handles token storage, automatic refresh on 401, and thread-safe concurrent access.

```swift
let keychain = Keychain(service: "com.example.myapp")

let oauth = OAuthAuthenticationProvider(
    store: keychain,
    key: "oauth-token",
    client: baseClient,
    tokenURL: #url("https://auth.example.com/oauth/token"),
    clientID: "my-client-id",
    clientSecret: "my-client-secret",
    scope: "read write"
)

let client = SessionClient(URLSessionNetworkSession())
    .baseURL(#url("https://api.example.com"))
    .authenticated(by: oauth)
```

### Storing a token after login

After a successful login flow, store the token so the provider can use and refresh it:

```swift
let token = OAuthToken(
    accessToken: response.accessToken,
    refreshToken: response.refreshToken,
    expiresAt: response.expiresAt
)
try await oauth.store(token)
```

### Signing out

```swift
try await oauth.clear()
```

---

## Per-request auth override

Requests can carry their own authentication that overrides the client-level provider:

```swift
struct AdminRequest: Request {
    var body: some Request<AdminData> {
        Endpoint()
            .path("admin/data")
            .decode(AdminData.self)
            .authenticated(by: AdminTokenProvider())
    }
}
```
