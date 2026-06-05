import Foundation
import SwiftNetworking
import SwiftNetworkingTesting
import Testing

@Suite
struct `Mock network session` {}

// MARK: - Fixtures
struct User: Codable, Hashable {

    // MARK: - Properties
    let id: Int
}

func endpoint(
    scheme: String = "https",
    host: String = "api.example.com"
) -> Endpoint {

    Endpoint(BaseURL(
        scheme: scheme,
        host: host
    ))
}

// MARK: - Authentication
final class StubAuthenticationProvider: AuthenticationProvider, @unchecked Sendable {

    // MARK: - Properties
    private let lock = NSLock()
    private var token: String
    private let refreshedToken: String
    private var _refreshCount = 0

    var refreshCount: Int {
        lock.withLock { _refreshCount }
    }

    // MARK: - Initializer
    init(
        token: String = "token-1",
        refreshedToken: String = "token-2"
    ) {

        self.token = token
        self.refreshedToken = refreshedToken
    }

    // MARK: - AuthenticationProvider
    func authenticate(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> PreparedRequest {

        let current = lock.withLock { token }
        var request = request
        request.headers = (request.headers ?? Headers())
            .appending(
                key: .authorization,
                value: "Bearer \(current)"
            )
        return request
    }

    func refresh() async throws(SwiftNetworkingError) {
        lock.withLock {
            _refreshCount += 1
            token = refreshedToken
        }
    }
}
