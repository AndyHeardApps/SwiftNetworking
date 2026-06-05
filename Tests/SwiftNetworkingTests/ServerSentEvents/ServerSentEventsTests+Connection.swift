import Foundation
import Testing
@testable import SwiftNetworking

extension `Server-sent events` {

    @Suite
    struct Connection {

        @Test
        func `scripted lines yield the expected events in order`() async {

            let task = MockServerSentEventsNetworkTask(lines: [
                .success("data: first"),
                .success(""),
                .success("data: second"),
                .success("")
            ])
            let connection = ServerSentEventsConnection(task: task)

            let events = connection.events
            await connection.open()
            var received: [ServerSentEvent] = []

            do {
                for try await event in events {
                    received.append(event)
                }
            } catch {}

            #expect(received == [
                ServerSentEvent(data: "first"),
                ServerSentEvent(data: "second")
            ])
        }

        @Test
        func `a normal stream end finishes the events stream`() async {

            let task = MockServerSentEventsNetworkTask(lines: [
                .success("data: only"),
                .success("")
            ])
            let connection = ServerSentEventsConnection(task: task)

            let events = connection.events
            await connection.open()
            var received: [ServerSentEvent] = []

            do {
                for try await event in events {
                    received.append(event)
                }
            } catch {}

            #expect(received == [ServerSentEvent(data: "only")])
        }

        @Test
        func `a scripted failure finishes the stream throwing`() async {

            let task = MockServerSentEventsNetworkTask(lines: [
                .success("data: partial"),
                .success(""),
                .failure(.transport(URLError(.networkConnectionLost)))
            ])
            let connection = ServerSentEventsConnection(task: task)

            let events = connection.events
            await connection.open()

            await #expect(throws: SwiftNetworkingError.self) {
                for try await _ in events {}
            }
        }

        @Test
        func `current status is created before open`() {

            let task = MockServerSentEventsNetworkTask(lines: [])
            let connection = ServerSentEventsConnection(task: task)

            #expect(connection.currentStatus == .created)
        }

        @Test
        func `open is idempotent`() async {

            let task = MockServerSentEventsNetworkTask(lines: [
                .success("data: once"),
                .success("")
            ])
            let connection = ServerSentEventsConnection(task: task)
            let events = connection.events

            await connection.open()
            await connection.open()

            var received: [ServerSentEvent] = []
            do {
                for try await event in events {
                    received.append(event)
                }
            } catch {}

            #expect(received.count == 1)
        }

        @Test
        func `the last event id is surfaced from the parser`() async {

            let task = MockServerSentEventsNetworkTask(lines: [
                .success("id: 99"),
                .success("data: payload"),
                .success("")
            ])
            let connection = ServerSentEventsConnection(task: task)

            let events = connection.events
            await connection.open()

            do {
                for try await _ in events {}
            } catch {}

            #expect(connection.lastEventID == "99")
        }
    }
}
