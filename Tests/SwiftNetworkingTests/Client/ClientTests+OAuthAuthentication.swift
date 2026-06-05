import Foundation
import Synchronization
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct OAuthAuthentication {

        @Test
        func `authenticate applies the bearer access token`() async throws {

            let store = InMemorySecretStore()
            let provider = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                token
            }

            try await provider.store(
                OAuthToken(
                    accessToken: "access-123",
                    refreshToken: "refresh-123"
                )
            )

            let request = try await provider.authenticate(PreparedRequest())

            let header = request.headers?.values(forKey: .authorization)
            #expect(header?.values.contains("Bearer access-123") == true)
        }

        @Test
        func `authenticate without stored credentials throws`() async throws {

            let store = InMemorySecretStore()
            let provider = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                token
            }

            await #expect(throws: SwiftNetworkingError.self) {
                try await provider.authenticate(PreparedRequest())
            }
        }

        @Test
        func `an expired token is refreshed before the header is applied`() async throws {

            let store = InMemorySecretStore()
            let provider = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                OAuthToken(
                    accessToken: "fresh-access",
                    refreshToken: token.refreshToken,
                    expiresAt: Date(timeIntervalSinceNow: 3600)
                )
            }

            try await provider.store(
                OAuthToken(
                    accessToken: "stale-access",
                    refreshToken: "refresh-123",
                    expiresAt: Date(timeIntervalSinceNow: -60)
                )
            )

            let request = try await provider.authenticate(PreparedRequest())

            let header = request.headers?.values(forKey: .authorization)
            #expect(header?.values.contains("Bearer fresh-access") == true)
        }

        @Test
        func `refresh without a refresh token throws`() async throws {

            let store = InMemorySecretStore()
            let provider = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                token
            }

            try await provider.store(OAuthToken(accessToken: "access-123"))

            await #expect(throws: SwiftNetworkingError.self) {
                try await provider.refresh()
            }
        }

        @Test
        func `refresh persists the new token pair`() async throws {

            let store = InMemorySecretStore()
            let provider = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                OAuthToken(
                    accessToken: "rotated-access",
                    refreshToken: "rotated-refresh"
                )
            }

            try await provider.store(
                OAuthToken(
                    accessToken: "access-123",
                    refreshToken: "refresh-123"
                )
            )

            try await provider.refresh()

            let reread = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                token
            }

            let request = try await reread.authenticate(PreparedRequest())
            let header = request.headers?.values(forKey: .authorization)
            #expect(header?.values.contains("Bearer rotated-access") == true)
        }

        @Test
        func `concurrent refreshes coalesce into a single exchange`() async throws {

            let store = InMemorySecretStore()
            let counter = Mutex(0)
            let provider = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                counter.withLock { $0 += 1 }
                try? await Task.sleep(for: .milliseconds(20))
                return OAuthToken(
                    accessToken: "coalesced-access",
                    refreshToken: "rotated-refresh"
                )
            }

            try await provider.store(
                OAuthToken(
                    accessToken: "access-123",
                    refreshToken: "refresh-123"
                )
            )

            try await withThrowingTaskGroup(of: Void.self) { group in
                for _ in 0..<8 {
                    group.addTask {
                        try await provider.refresh()
                    }
                }

                try await group.waitForAll()
            }

            #expect(counter.withLock { $0 } == 1)
            let request = try await provider.authenticate(PreparedRequest())
            let header = request.headers?.values(forKey: .authorization)
            #expect(header?.values.contains("Bearer coalesced-access") == true)
        }

        @Test
        func `a persisted token survives a provider restart`() async throws {

            let store = InMemorySecretStore()
            let seeding = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                token
            }

            try await seeding.store(
                OAuthToken(
                    accessToken: "persisted-access",
                    refreshToken: "refresh-123"
                )
            )

            let restarted = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                token
            }

            let request = try await restarted.authenticate(PreparedRequest())

            let header = request.headers?.values(forKey: .authorization)
            #expect(header?.values.contains("Bearer persisted-access") == true)
        }

        @Test
        func `clear removes the stored credentials`() async throws {

            let store = InMemorySecretStore()
            let provider = OAuthAuthenticationProvider(
                store: store,
                key: "primary"
            ) { token in
                token
            }

            try await provider.store(
                OAuthToken(
                    accessToken: "access-123",
                    refreshToken: "refresh-123"
                )
            )

            try await provider.clear()

            await #expect(throws: SwiftNetworkingError.self) {
                try await provider.authenticate(PreparedRequest())
            }
        }

        @Test
        func `the standard exchange posts a refresh grant to the token endpoint`() async throws {

            let session = MockNetworkSession()
            session.enqueue(
                Response(
                    statusCode: .ok,
                    headers: Headers(),
                    content: Data(
                        #"{"access_token":"server-access","refresh_token":"server-refresh","expires_in":3600}"#.utf8
                    )
                )
            )
            let refreshClient = SessionClient(session)
            let store = InMemorySecretStore()
            let tokenURL = BaseURL(
                scheme: "https",
                host: "auth.example.com"
            )
            let provider = OAuthAuthenticationProvider(
                store: store,
                key: "primary",
                client: refreshClient,
                tokenURL: tokenURL,
                clientID: "client-abc"
            )
            try await provider.store(
                OAuthToken(
                    accessToken: "access-123",
                    refreshToken: "refresh-123"
                )
            )

            try await provider.refresh()

            let captured = session.capturedRequests[0]
            #expect(captured.method == .post)
            #expect(captured.url?.host == "auth.example.com")
            let body = try #require(captured.body)

            guard case let .inline(data) = body else {
                Issue.record("expected an inline body")
                return
            }

            let encoded = String(
                decoding: data,
                as: UTF8.self
            )
            #expect(encoded.contains("grant_type=refresh_token"))
            #expect(encoded.contains("refresh_token=refresh-123"))
            #expect(encoded.contains("client_id=client-abc"))

            let request = try await provider.authenticate(PreparedRequest())
            let header = request.headers?.values(forKey: .authorization)
            #expect(header?.values.contains("Bearer server-access") == true)
        }
    }
}
