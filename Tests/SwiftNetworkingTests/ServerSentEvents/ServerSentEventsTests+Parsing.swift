import Foundation
import Testing
@testable import SwiftNetworking

extension `Server-sent events` {

    @Suite
    struct Parsing {

        @Test
        func `a single data line dispatches on the blank line`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    "data: hello",
                    ""
                ],
                into: &parser
            )

            #expect(events == [ServerSentEvent(data: "hello")])
        }

        @Test
        func `multiple data lines are joined with a newline`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    "data: first",
                    "data: second",
                    ""
                ],
                into: &parser
            )

            #expect(events == [ServerSentEvent(data: "first\nsecond")])
        }

        @Test
        func `the event field is captured as a typed event type`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    "event: update",
                    "data: payload",
                    ""
                ],
                into: &parser
            )

            #expect(events.first?.event == "update")
        }

        @Test
        func `the id field is captured and surfaced as the last event id`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    "id: 42",
                    "data: payload",
                    ""
                ],
                into: &parser
            )

            #expect(events.first?.id == "42")
            #expect(parser.lastEventID == "42")
        }

        @Test
        func `the last event id persists across events without an id`() {

            var parser = `Server-sent events`.parser()

            let _ = `Server-sent events`.consume(
                [
                    "id: 7",
                    "data: first",
                    ""
                ],
                into: &parser
            )
            let events = `Server-sent events`.consume(
                [
                    "data: second",
                    ""
                ],
                into: &parser
            )

            #expect(events.first?.id == "7")
            #expect(parser.lastEventID == "7")
        }

        @Test
        func `a numeric retry field is parsed as a duration in milliseconds`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    "retry: 3000",
                    "data: payload",
                    ""
                ],
                into: &parser
            )

            #expect(events.first?.retry == .milliseconds(3000))
        }

        @Test
        func `a non-numeric retry field is ignored`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    "retry: soon",
                    "data: payload",
                    ""
                ],
                into: &parser
            )

            #expect(events.first?.retry == nil)
        }

        @Test
        func `a comment line is ignored`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    ": keep-alive",
                    "data: payload",
                    ""
                ],
                into: &parser
            )

            #expect(events == [ServerSentEvent(data: "payload")])
        }

        @Test
        func `a blank line with no buffered data dispatches nothing`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    "",
                    ""
                ],
                into: &parser
            )

            #expect(events.isEmpty)
        }

        @Test
        func `a field line with no colon is treated as an empty value`() {

            var parser = `Server-sent events`.parser()

            let events = `Server-sent events`.consume(
                [
                    "data",
                    ""
                ],
                into: &parser
            )

            #expect(events == [ServerSentEvent(data: "")])
        }
    }
}
