import Foundation
import Testing
@testable import SwiftNetworking

extension `Server-sent events` {

    @Suite
    struct Decoding {

        @Test
        func `decoded parses a json data body`() throws {

            let event = ServerSentEvent(data: #"{"id":7,"name":"btc"}"#)

            let payload = try event.decoded(`Server-sent events`.Payload.self)

            #expect(payload == `Server-sent events`.Payload(id: 7, name: "btc"))
        }

        @Test
        func `decoded throws a decoding error for malformed json`() {

            let event = ServerSentEvent(data: "not json")

            #expect(throws: SwiftNetworkingError.self) {
                let _ = try event.decoded(`Server-sent events`.Payload.self)
            }
        }

        // MARK: - Event type and ID

        @Test
        func `event type message static property`() {
            #expect(ServerSentEvent.EventType.message.rawValue == "message")
        }

        @Test
        func `event type description`() {
            let type = ServerSentEvent.EventType("recentchange")
            #expect(type.description == "recentchange")
        }

        @Test
        func `event id description`() {
            let id = ServerSentEvent.ID("42")
            #expect(id.description == "42")
        }
    }
}
