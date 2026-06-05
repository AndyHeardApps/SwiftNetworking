import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Reauthentication {

        @Test
        func `non-401 response skips refresh`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session).authenticated(by: provider)

            let _ = try await client.send(Endpoint())

            #expect(provider.refreshCallCount == 0)
        }

        @Test
        func `401 triggers refresh and resend`() async throws {

            let session = MockNetworkSession()
            session.enqueue(response(statusCode: .unauthorized))
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session).authenticated(by: provider)

            let response = try await client.send(Endpoint())

            #expect(provider.refreshCallCount == 1)
            #expect(session.capturedRequests.count == 2)
            #expect(response.statusCode == .ok)
        }

        @Test
        func `resend uses re-authenticated request`() async throws {

            let session = MockNetworkSession()
            session.enqueue(response(statusCode: .unauthorized))
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            provider.headerValue = "refreshed-token"
            let client = SessionClient(session).authenticated(by: provider)

            let _ = try await client.send(Endpoint())

            let authHeader = session.capturedRequests[1].headers?.values(forKey: .authorization)
            #expect(authHeader?.values.contains("refreshed-token") == true)
        }

        @Test
        func `refresh error propagates`() async throws {

            let session = MockNetworkSession()
            session.enqueue(response(statusCode: .unauthorized))
            let provider = MockAuthenticationProvider()
            provider.refreshError = .transport(URLError(.userAuthenticationRequired))
            let client = SessionClient(session).authenticated(by: provider)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint())
            }

            #expect(provider.refreshCallCount == 1)
        }
    }
}
