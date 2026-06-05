import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct `Any client` {

        @Test
        func `erased client forwards execute correctly`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse(body: Data("erased".utf8)))
            let client = SessionClient(session).eraseToAnyClient()

            let response = try await client.send(Endpoint())

            #expect(response.content == Data("erased".utf8))
        }

        @Test
        func `double wrap does not add an extra hop`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let base = SessionClient(session).eraseToAnyClient()
            let rewrapped = AnyClient(base)

            let _ = try await rewrapped.send(Endpoint())

            #expect(session.capturedRequests.count == 1)
        }
    }
}
