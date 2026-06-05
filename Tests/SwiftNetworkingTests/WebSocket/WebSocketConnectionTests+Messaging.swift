import Foundation
import Testing
@testable import SwiftNetworking

extension `WebSocket layer` {

    @Suite
    struct Messaging {

        @Test
        func `open resumes the task and decodes scripted frames`() async throws {

            let task = MockWebSocketNetworkTask(incoming: [
                .success(.text("tick:1")),
                .success(.text("tick:2")),
                .failure(.cancelled)
            ])
            let connection = WebSocketConnection(
                task: task,
                sending: Outgoing.self,
                receiving: Incoming.self
            )

            let messages = connection.messages
            await connection.open()
            var received: [Incoming] = []

            do {
                for try await message in messages {
                    received.append(message)
                }
            } catch {}

            #expect(received == [.tick("1"), .tick("2")])
            #expect(task.currentStatus == .running)
        }

        @Test
        func `multiple message listeners each receive every frame`() async {

            let task = MockWebSocketNetworkTask(incoming: [
                .success(.text("tick:1")),
                .success(.text("tick:2")),
                .failure(.cancelled)
            ])
            let connection = WebSocketConnection(
                task: task,
                sending: Outgoing.self,
                receiving: Incoming.self
            )

            let first = connection.messages
            let second = connection.messages
            await connection.open()

            var firstReceived: [Incoming] = []
            do {
                for try await message in first {
                    firstReceived.append(message)
                }
            } catch {}

            var secondReceived: [Incoming] = []
            do {
                for try await message in second {
                    secondReceived.append(message)
                }
            } catch {}

            #expect(firstReceived == [.tick("1"), .tick("2")])
            #expect(secondReceived == [.tick("1"), .tick("2")])
        }

        @Test
        func `send encodes the outgoing message`() async throws {

            let task = MockWebSocketNetworkTask()
            let connection = WebSocketConnection(
                task: task,
                sending: Outgoing.self,
                receiving: Incoming.self
            )

            try await connection.send(.subscribe("BTC"))

            #expect(task.sentMessages == [.text("sub:BTC")])
        }

        @Test
        func `a cancellation finishes the stream without throwing`() async throws {

            let task = MockWebSocketNetworkTask(incoming: [
                .success(.text("tick:1")),
                .failure(.cancelled)
            ])
            let connection = WebSocketConnection(
                task: task,
                sending: Outgoing.self,
                receiving: Incoming.self
            )

            let messages = connection.messages
            await connection.open()
            var received: [Incoming] = []

            for try await message in messages {
                received.append(message)
            }

            #expect(received == [.tick("1")])
        }

        @Test
        func `an abrupt drop finishes the stream with an error`() async {

            let task = MockWebSocketNetworkTask(incoming: [
                .success(.text("tick:1")),
                .failure(.transport(URLError(.networkConnectionLost)))
            ])
            let connection = WebSocketConnection(
                task: task,
                sending: Outgoing.self,
                receiving: Incoming.self
            )

            let messages = connection.messages
            await connection.open()
            var received: [Incoming] = []

            await #expect(throws: SwiftNetworkingError.self) {
                for try await message in messages {
                    received.append(message)
                }
            }

            #expect(received == [.tick("1")])
        }

        @Test
        func `a malformed frame finishes the stream with an error`() async {

            let task = MockWebSocketNetworkTask(incoming: [.success(.text("garbage"))])
            let connection = WebSocketConnection(
                task: task,
                sending: Outgoing.self,
                receiving: Incoming.self
            )

            await connection.open()

            await #expect(throws: SwiftNetworkingError.self) {
                for try await _ in connection.messages {}
            }
        }

        @Test
        func `ping succeeds and reaches the transport`() async throws {

            let task = MockWebSocketNetworkTask()
            let connection = WebSocketConnection(
                task: task,
                sending: Outgoing.self,
                receiving: Incoming.self
            )

            try await connection.ping()

            #expect(task.pingCount == 1)
        }

        // MARK: - Message type coverage

        @Test
        func `string incoming message decodes a data frame as utf8`() throws {

            let data = Data("hello world".utf8)
            let decoded = try String(WebSocketMessage.data(data))

            #expect(decoded == "hello world")
        }

        @Test
        func `string incoming message throws for non-utf8 data frame`() {

            #expect(throws: SwiftNetworkingError.self) {
                _ = try String(WebSocketMessage.data(Data([0xFF, 0xFE])))
            }
        }

        @Test
        func `string outgoing message encodes as text frame`() throws {

            let message = try "ping".encode()

            guard case .text(let text) = message else {
                Issue.record("expected a text frame")
                return
            }

            #expect(text == "ping")
        }

        @Test
        func `decoded throws for malformed json on text frame`() {

            let message = WebSocketMessage.text("not-valid-json")

            #expect(throws: SwiftNetworkingError.self) {
                _ = try message.decoded(Payload.self)
            }
        }

        @Test
        func `decoded throws for malformed json on data frame`() {

            let message = WebSocketMessage.data(Data("not-valid-json".utf8))

            #expect(throws: SwiftNetworkingError.self) {
                _ = try message.decoded(Payload.self)
            }
        }

        @Test
        func `json helpers round-trip a codable payload`() throws {

            let payload = Payload(
                id: 7,
                name: "btc"
            )

            let message = try WebSocketMessage.json(payload)
            let decoded = try message.decoded(Payload.self)

            #expect(decoded == payload)
        }

        @Test
        func `json helpers honour the requested frame type`() throws {

            let payload = Payload(
                id: 7,
                name: "btc"
            )

            let textMessage = try WebSocketMessage.json(payload)
            let explicitTextMessage = try WebSocketMessage.json(payload, as: .text)
            let binaryMessage = try WebSocketMessage.json(payload, as: .binary)

            guard case .text = textMessage else {
                Issue.record("expected the default frame to be text")
                return
            }
            guard case .text = explicitTextMessage else {
                Issue.record("expected an explicit text frame")
                return
            }
            guard case .data = binaryMessage else {
                Issue.record("expected a binary frame")
                return
            }

            #expect(try textMessage.decoded(Payload.self) == payload)
            #expect(try binaryMessage.decoded(Payload.self) == payload)
        }
    }
}

// MARK: - Payload
extension `WebSocket layer`.Messaging {

    private struct Payload: Codable, Equatable {

        // MARK: Properties
        let id: Int
        let name: String
    }
}
