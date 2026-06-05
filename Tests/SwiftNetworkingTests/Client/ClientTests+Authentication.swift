import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Authentication {

        @Test
        func `authenticate is called for every request`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session).authenticated(by: provider)

            let _ = try await client.send(Endpoint())
            let _ = try await client.send(Endpoint())

            #expect(provider.authenticateCallCount == 2)
        }

        @Test
        func `authenticated header is present in forwarded request`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            provider.headerValue = "Bearer secret"
            let client = SessionClient(session).authenticated(by: provider)

            let _ = try await client.send(Endpoint())
            let header = session.capturedRequests[0].headers?.values(forKey: .authorization)

            #expect(header?.values.contains("Bearer secret") == true)
        }

        @Test
        func `authenticate error propagates`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            provider.authenticateError = .transport(URLError(.userAuthenticationRequired))
            let client = SessionClient(session).authenticated(by: provider)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint())
            }
            #expect(session.capturedRequests.isEmpty)
        }
    }
}
