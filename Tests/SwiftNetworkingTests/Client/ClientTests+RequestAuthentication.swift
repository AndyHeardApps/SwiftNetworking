import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct RequestAuthentication {

        @Test
        func `authenticated adds the header and calls authenticate once`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            provider.headerValue = "Bearer secret"
            let client = SessionClient(session)

            let _ = try await client.send(Endpoint().authenticated(by: provider))

            #expect(provider.authenticateCallCount == 1)
            let header = session.capturedRequests[0].headers?.values(forKey: .authorization)
            #expect(header?.values.contains("Bearer secret") == true)
        }

        @Test
        func `a request without authenticated never calls the provider`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session)

            let _ = try await client.send(Endpoint())

            #expect(provider.authenticateCallCount == 0)
        }

        @Test
        func `authenticated before other modifiers still adds the header`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session)

            let _ = try await client.send(
                Endpoint()
                    .authenticated(by: provider)
                    .headers([.accept: "application/json"] as Headers)
            )

            let header = session.capturedRequests[0].headers?.values(forKey: .authorization)
            #expect(header?.values.contains("mock-token") == true)
        }

        @Test
        func `authenticated after other modifiers still adds the header`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session)

            let _ = try await client.send(
                Endpoint()
                    .headers([.accept: "application/json"] as Headers)
                    .authenticated(by: provider)
            )

            let header = session.capturedRequests[0].headers?.values(forKey: .authorization)
            #expect(header?.values.contains("mock-token") == true)
        }

        @Test
        func `authenticated composes with decode`() async throws {

            let session = MockNetworkSession()
            session.enqueue(Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data(#"{"id":7}"#.utf8)
            ))
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session)

            let response = try await client.send(
                Endpoint().authenticated(by: provider).decode(User.self)
            )

            #expect(response.content == User(id: 7))
            #expect(provider.authenticateCallCount == 1)
            let header = session.capturedRequests[0].headers?.values(forKey: .authorization)
            #expect(header?.values.contains("mock-token") == true)
        }

        @Test
        func `a throwing provider propagates and nothing is sent`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            provider.authenticateError = .transport(URLError(.userAuthenticationRequired))
            let client = SessionClient(session)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint().authenticated(by: provider))
            }
            #expect(session.capturedRequests.isEmpty)
        }

        // MARK: - 401 recovery (folded into authenticated(by:))

        @Test
        func `a non-401 response skips the refresh`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session)

            let _ = try await client.send(Endpoint().authenticated(by: provider))

            #expect(provider.refreshCallCount == 0)
            #expect(session.capturedRequests.count == 1)
        }

        @Test
        func `a single authenticated call refreshes and resends once on a 401`() async throws {

            let session = MockNetworkSession()
            session.enqueue(response(statusCode: .unauthorized))
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            let client = SessionClient(session)

            let response = try await client.send(Endpoint().authenticated(by: provider))

            #expect(provider.authenticateCallCount == 2)
            #expect(provider.refreshCallCount == 1)
            #expect(session.capturedRequests.count == 2)
            #expect(response.statusCode == .ok)
        }

        @Test
        func `the resend carries the re-authenticated credentials`() async throws {

            let session = MockNetworkSession()
            session.enqueue(response(statusCode: .unauthorized))
            session.enqueue(okResponse())
            let provider = MockAuthenticationProvider()
            provider.headerValue = "refreshed-token"
            let client = SessionClient(session)

            let _ = try await client.send(Endpoint().authenticated(by: provider))

            let header = session.capturedRequests[1].headers?.values(forKey: .authorization)
            #expect(header?.values.contains("refreshed-token") == true)
        }

        @Test
        func `a refresh error propagates`() async throws {

            let session = MockNetworkSession()
            session.enqueue(response(statusCode: .unauthorized))
            let provider = MockAuthenticationProvider()
            provider.refreshError = .transport(URLError(.userAuthenticationRequired))
            let client = SessionClient(session)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint().authenticated(by: provider))
            }
            #expect(provider.refreshCallCount == 1)
        }
    }
}

// MARK: - User
extension `Client layer`.RequestAuthentication {

    private struct User: Codable, Equatable {

        // MARK: Properties
        let id: Int
    }
}
