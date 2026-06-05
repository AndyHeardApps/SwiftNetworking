import Foundation
import SwiftNetworking
import SwiftNetworkingTesting
import Testing

extension `Mock network session` {

    @Suite
    struct Routing {

        @Test
        func `requests route to the stub whose matcher matches`() async throws {

            let session = MockNetworkSession()
            session.stub(.host("a.example.com"), .json(User(id: 1)))
            session.stub(.host("b.example.com"), .json(User(id: 2)))
            let client = SessionClient(session)

            let first = try await client.send(endpoint(host: "a.example.com").decode(User.self))
            let second = try await client.send(endpoint(host: "b.example.com").decode(User.self))

            #expect(first.content == User(id: 1))
            #expect(second.content == User(id: 2))
        }

        @Test
        func `path and method combine through the and operator`() async throws {

            let session = MockNetworkSession()
            session.stub(.method(.post) && .path("users"), .json(User(id: 7)))
            let client = SessionClient(session)

            let response = try await client.send(
                endpoint()
                    .method(.post)
                    .path("users")
                    .decode(User.self)
            )

            #expect(response.content == User(id: 7))
        }

        @Test
        func `the any fallback serves requests that match no stub`() async throws {

            let session = MockNetworkSession()
            session.stub(.host("other.example.com"), .json(User(id: 1)))
            session.enqueue(.json(User(id: 99)))
            let client = SessionClient(session)

            let response = try await client.send(endpoint().decode(User.self))

            #expect(response.content == User(id: 99))
        }

        @Test
        func `the not operator excludes matching requests`() async throws {

            let session = MockNetworkSession()
            session.stub(!.path("health"), .json(User(id: 5)))
            let client = SessionClient(session)

            let response = try await client.send(
                endpoint()
                    .path("users")
                    .decode(User.self)
            )

            #expect(response.content == User(id: 5))
        }

        @Test
        func `an unmatched request fails with a transport error`() async throws {

            let session = MockNetworkSession()
            let client = SessionClient(session)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(endpoint())
            }
        }
    }
}
