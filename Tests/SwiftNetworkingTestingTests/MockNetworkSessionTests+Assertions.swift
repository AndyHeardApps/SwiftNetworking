import Foundation
import SwiftNetworking
import SwiftNetworkingTesting
import Testing

extension `Mock network session` {

    @Suite
    struct Assertions {

        @Test
        func `expectRequest passes when a matching request was recorded`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.ok())
            let client = SessionClient(session)

            let _ = try await client.send(endpoint().path("users"))

            session.expectRequest(.path("users"))
            session.expectRequestCount(.any, 1)
            session.expectNoRequest(.path("missing"))
        }

        @Test
        func `expectRequest records an issue when nothing matches`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.ok())
            let client = SessionClient(session)

            let _ = try await client.send(endpoint().path("users"))

            withKnownIssue {
                session.expectRequest(.path("missing"))
            }
        }

        @Test
        func `the closure form exposes the matched request`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.ok())
            let client = SessionClient(session)

            let _ = try await client.send(endpoint().path("users"))

            session.expectRequest(.path("users")) { request in
                #expect(request.path == "users")
            }
        }

        @Test
        func `field readers return the rendered bearer header and body`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.ok())
            let client = SessionClient(session)

            let _ = try await client.send(
                endpoint()
                    .method(.post)
                    .headers(Headers.Header(
                        key: .authorization,
                        value: "Bearer xyz"
                    ))
                    .query(Query.Item.string(
                        key: "page",
                        value: "2"
                    ))
                    .body(User(id: 7))
            )

            let request = try #require(session.requests.first)

            #expect(request.bearerToken == "xyz")
            #expect(request.headerValue(.authorization) == "Bearer xyz")
            #expect(request.queryValue("page") == "2")
            #expect(try request.decodedBody(User.self) == User(id: 7))
        }
    }
}
