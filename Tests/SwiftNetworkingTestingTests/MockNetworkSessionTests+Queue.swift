import Foundation
import SwiftNetworking
import SwiftNetworkingTesting
import Testing

extension `Mock network session` {

    @Suite
    struct Queue {

        @Test
        func `an ordered queue drives a real authentication refresh to success`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.unauthorized)
            session.enqueue(.json(User(id: 1)))
            let provider = StubAuthenticationProvider()
            let client = SessionClient(session).authenticated(by: provider)

            let response = try await client.send(endpoint().decode(User.self))

            #expect(response.content == User(id: 1))
            #expect(provider.refreshCount == 1)
            #expect(session.requests.count == 2)
            #expect(session.requests[1].bearerToken == "token-2")
        }

        @Test
        func `an ordered queue drives a real retry policy to success`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.serverError)
            session.enqueue(.serverError)
            session.enqueue(.json(User(id: 3)))
            let policy = RetryPolicy(maxRetries: 3) { result, _, _ in
                if case let .success(response) = result {
                    return response.statusCode == .internalServerError
                }
                return false
            }
            let client = SessionClient(session).retry(policy)

            let response = try await client.send(endpoint().decode(User.self))

            #expect(response.content == User(id: 3))
            #expect(session.requests.count == 3)
        }

        @Test
        func `a single-response stub stays sticky across repeated matches`() async throws {

            let session = MockNetworkSession()
            session.stub(.any, .json(User(id: 8)))
            let client = SessionClient(session)

            let first = try await client.send(endpoint().decode(User.self))
            let second = try await client.send(endpoint().decode(User.self))

            #expect(first.content == User(id: 8))
            #expect(second.content == User(id: 8))
        }

        @Test
        func `a multi-response stub advances then sticks on its last response`() async throws {

            let session = MockNetworkSession()
            session.stub(.any, responses: [.json(User(id: 1)), .json(User(id: 2))])
            let client = SessionClient(session)

            let first = try await client.send(endpoint().decode(User.self))
            let second = try await client.send(endpoint().decode(User.self))
            let third = try await client.send(endpoint().decode(User.self))

            #expect(first.content == User(id: 1))
            #expect(second.content == User(id: 2))
            #expect(third.content == User(id: 2))
        }
    }
}
