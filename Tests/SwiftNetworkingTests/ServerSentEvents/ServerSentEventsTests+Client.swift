import Foundation
import Testing
@testable import SwiftNetworking

extension `Server-sent events` {

    @Suite
    struct Client {

        @Test
        func `serverSentEvents opens a get carrying the event-stream accept header`() async throws {

            let session = MockNetworkSession()

            let _ = try await SessionClient(session).serverSentEvents(
                Endpoint(BaseURL(
                    scheme: "https",
                    host: "stream.example.com"
                ))
                    .path("events")
            )

            #expect(session.capturedServerSentEventsRequests.count == 1)
            let captured = session.capturedServerSentEventsRequests[0]

            #expect(captured.method == .get)
            #expect(captured.path == "events")
            let accept = captured.headers?.values(forKey: .accept)

            #expect(accept?.values.contains(ContentType.eventStream.rawValue) == true)
        }

        @Test
        func `an explicit accept header is preserved`() async throws {

            let session = MockNetworkSession()

            let _ = try await SessionClient(session).serverSentEvents(
                Endpoint(BaseURL(
                    scheme: "https",
                    host: "stream.example.com"
                ))
                    .path("events")
                    .headers(Headers.Header(
                        key: .accept,
                        value: ContentType.json.rawValue
                    ))
            )

            let captured = session.capturedServerSentEventsRequests[0]
            let accept = captured.headers?.values(forKey: .accept)

            #expect(accept?.values.contains(ContentType.json.rawValue) == true)
            #expect(accept?.values.contains(ContentType.eventStream.rawValue) == false)
        }

        @Test
        func `request authentication is applied before opening`() async throws {

            let session = MockNetworkSession()
            let provider = MockAuthenticationProvider()

            let _ = try await SessionClient(session).serverSentEvents(
                Endpoint(BaseURL(
                    scheme: "https",
                    host: "stream.example.com"
                ))
                    .path("events")
                    .authenticated(by: provider)
            )

            #expect(provider.authenticateCallCount == 1)
            let captured = session.capturedServerSentEventsRequests[0]
            let header = captured.headers?.values(forKey: .authorization)

            #expect(header?.values.contains("mock-token") == true)
        }
    }
}
