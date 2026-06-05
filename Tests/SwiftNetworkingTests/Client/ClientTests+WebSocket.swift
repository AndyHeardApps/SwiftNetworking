import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct WebSocket {

        @Test
        func `webSocket renders the dsl and applies request authentication`() async throws {

            let session = MockNetworkSession()
            let provider = MockAuthenticationProvider()

            let _ = try await SessionClient(session).webSocket(
                Endpoint(BaseURL(
                    scheme: "wss",
                    host: "stream.example.com"
                ))
                    .path("v1")
                    .authenticated(by: provider),
                sending: WebSocketMessage.self,
                receiving: WebSocketMessage.self
            )

            #expect(session.capturedWebSocketRequests.count == 1)
            let captured = session.capturedWebSocketRequests[0]

            #expect(captured.path == "v1")
            #expect(captured.url?.scheme == "wss")
            #expect(provider.authenticateCallCount == 1)
            let header = captured.headers?.values(forKey: .authorization)

            #expect(header?.values.contains("mock-token") == true)
        }

        @Test
        func `the connection opens and exchanges typed messages`() async throws {

            let session = MockNetworkSession()
            session.enqueueWebSocket(.text("hello"))
            session.enqueueWebSocket(.cancelled)
            let connection = try await SessionClient(session).webSocket(
                Endpoint(BaseURL(
                    scheme: "wss",
                    host: "stream.example.com"
                )),
                sending: WebSocketMessage.self,
                receiving: WebSocketMessage.self
            )

            await connection.open()
            try await connection.send(.text("ping"))
            var received: [WebSocketMessage] = []

            do {
                for try await message in connection.messages {
                    received.append(message)
                }
            } catch {}

            #expect(received == [.text("hello")])
            #expect(session.lastWebSocketTask?.sentMessages == [.text("ping")])
        }
    }
}
