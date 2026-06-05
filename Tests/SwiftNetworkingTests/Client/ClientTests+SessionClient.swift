import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct `Session client` {

        @Test
        func `sends request and returns response`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse(body: Data("hello".utf8)))

            let response = try await SessionClient(session).send(Endpoint())

            #expect(response.statusCode == .ok)
            #expect(response.content == Data("hello".utf8))
        }

        @Test
        func `transport error propagates`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))
            await #expect(throws: SwiftNetworkingError.self) {
                try await SessionClient(session).send(Endpoint())
            }
        }

        @Test
        func `request is forwarded to session`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let _ = try await SessionClient(session)
                .send(Endpoint().method(.post).path("users"))

            let captured = session.capturedRequests
            #expect(captured.count == 1)
            #expect(captured[0].method == .post)
            #expect(captured[0].path == "users")
        }
    }
}
