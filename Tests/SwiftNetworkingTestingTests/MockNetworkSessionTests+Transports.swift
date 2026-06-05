import Foundation
import SwiftNetworking
import SwiftNetworkingTesting
import Testing

extension `Mock network session` {

    @Suite
    struct Transports {

        @Test
        func `upload bodies are captured`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.ok())
            let client = SessionClient(session)
            let payload = Data("payload".utf8)

            let _ = try await client.send(
                endpoint()
                    .method(.post)
                    .upload(payload)
            )

            #expect(session.uploadBodies.count == 1)
            guard case let .data(captured) = session.uploadBodies.first else {
                Issue.record("Expected an in-memory upload body")
                return
            }
            #expect(captured == payload)
        }

        @Test
        func `downloads stage data to a file`() async throws {

            let session = MockNetworkSession()
            let contents = Data("file-bytes".utf8)
            session.stubDownload(.any, .data(contents))
            let client = SessionClient(session)
            let destination = FileManager.default.temporaryDirectory
                .appendingPathComponent("swiftnetworking-test-\(UUID().uuidString)")

            let response = try await client.download(
                endpoint().path("file"),
                to: destination
            )

            let written = try Data(contentsOf: response.content)
            #expect(written == contents)
            try? FileManager.default.removeItem(at: destination)
        }

        @Test
        func `web socket scripts deliver incoming messages and capture sent ones`() async throws {

            let session = MockNetworkSession()
            session.stubWebSocket(
                .any,
                MockWebSocketScript
                    .text("hello")
                    .failing(with: .transport(URLError(.cancelled)))
            )
            let connection = try await SessionClient(session).webSocket(
                endpoint(scheme: "wss").path("v1"),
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

        @Test
        func `server-sent event scripts are parsed into events`() async throws {

            let session = MockNetworkSession()
            session.stubServerSentEvents(
                .any,
                .events([
                    ServerSentEvent(data: "hello"),
                    ServerSentEvent(data: "world")
                ])
            )
            let connection = try await SessionClient(session).serverSentEvents(
                endpoint(host: "stream.example.com").path("events")
            )

            await connection.open()
            var datas: [String] = []
            for try await event in connection.events {
                datas.append(event.data)
            }

            #expect(datas == ["hello", "world"])
        }
    }
}
