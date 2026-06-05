import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct `Server-sent events` {
}

// MARK: - Helpers
extension `Server-sent events` {

    static func parser() -> ServerSentEventParser {
        ServerSentEventParser()
    }

    static func consume(
        _ lines: [String],
        into parser: inout ServerSentEventParser
    ) -> [ServerSentEvent] {

        var events: [ServerSentEvent] = []

        for line in lines {
            if let event = parser.consume(line) {
                events.append(event)
            }
        }

        return events
    }
}

// MARK: - Payload
extension `Server-sent events` {

    struct Payload: Codable, Equatable {

        // MARK: Properties
        let id: Int
        let name: String
    }
}
