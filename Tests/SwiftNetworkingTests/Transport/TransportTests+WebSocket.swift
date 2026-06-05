import Foundation
import Testing
@testable import SwiftNetworking

extension `Transport layer` {

    @Suite
    struct WebSocket {

        @Test
        func `send captures the encoded frame`() async throws {

            let task = MockWebSocketNetworkTask()

            try await task.send(.text("hello"))

            #expect(task.sentMessages == [.text("hello")])
        }

        @Test
        func `receive returns enqueued frames in order`() async throws {

            let task = MockWebSocketNetworkTask(incoming: [
                .success(.text("a")),
                .success(.data(Data("b".utf8)))
            ])

            let first = try await task.receive()
            let second = try await task.receive()

            #expect(first == .text("a"))
            #expect(second == .data(Data("b".utf8)))
        }

        @Test
        func `receive throws the enqueued terminal error`() async {

            let task = MockWebSocketNetworkTask(incoming: [
                .failure(.transport(URLError(.networkConnectionLost)))
            ])

            await #expect(throws: SwiftNetworkingError.self) {
                try await task.receive()
            }
        }

        @Test
        func `sendPing resolves and counts`() async throws {

            let task = MockWebSocketNetworkTask()

            try await task.sendPing()

            #expect(task.pingCount == 1)
        }

        @Test
        func `a dropped ping suspends until close`() async throws {

            let task = MockWebSocketNetworkTask(dropPongs: true)

            let pinged = Task { try await task.sendPing() }
            task.close(
                with: .normalClosure,
                reason: nil
            )
            try await pinged.value

            #expect(task.pingCount == 1)
        }

        @Test
        func `a failed request finishes the events stream on resume`() async {

            let task = URLSessionWebSocketNetworkTask(
                urlRequest: .failure(.invalidRequest("bad url")),
                session: URLSession(configuration: .ephemeral)
            )

            task.resume()

            for await _ in task.events {}

            #expect(task.currentStatus == .failed)
        }

        @Test
        func `receive after a local close reports cancellation, not a transport error`() async throws {

            let task = URLSessionWebSocketNetworkTask(
                urlRequest: .success(URLRequest(url: URL(string: "wss://example.com/socket")!)),
                session: URLSession(configuration: .ephemeral)
            )

            task.resume()
            task.close(
                with: .normalClosure,
                reason: nil
            )

            do {
                let _ = try await task.receive()
                Issue.record("expected receive to throw after close")
            } catch {
                #expect(error.isCancellation)
            }
        }

        @Test
        func `close transitions status and emits a closed event`() async {

            let task = MockWebSocketNetworkTask()
            task.resume()

            let collector = Task { () -> [WebSocketTaskEvent] in
                var events: [WebSocketTaskEvent] = []

                for await event in task.events {
                    events.append(event)
                }

                return events
            }

            task.close(
                with: .goingAway,
                reason: nil
            )
            let collected = await collector.value

            #expect(task.currentStatus == .cancelled)
            #expect(collected == [.closed(.goingAway, reason: nil)])
        }
    }
}
