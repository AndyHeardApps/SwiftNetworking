import Testing
@testable import SwiftNetworking

extension `Result builders` {

    @Suite
    struct Components {

        @Test
        func `tuple description`() {

            let firstHeader = Headers.Header(
                key: .accept,
                value: "application/json"
            )
            let secondHeader = Headers.Header(
                key: .contentType,
                value: "text/plain"
            )
            let tuple = TupleComponent(
                firstHeader,
                secondHeader
            )

            #expect(tuple.description.contains("Accept"))
            #expect(tuple.description.contains("Content-Type"))
        }

        @Test
        func `conditional true description`() {

            let comp = _ConditionalComponent<Headers.Header, Headers.Header>(
                trueContent: Headers.Header(
                    key: .accept,
                    value: "application/json"
                )
            )

            #expect(comp.description.contains("Accept"))
        }

        @Test
        func `conditional false description`() {

            let comp = _ConditionalComponent<Headers.Header, Headers.Header>(
                falseContent: Headers.Header(
                    key: .contentType,
                    value: "text/plain"
                )
            )

            #expect(comp.description.contains("Content-Type"))
        }

        @Test
        func `optional present description`() {

            let comp = OptionalComponent(Headers.Header(
                key: .accept,
                value: "application/json"
            ))

            #expect(comp.description.contains("Accept"))
        }

        @Test
        func `optional absent description`() {

            let comp = OptionalComponent<Headers.Header>(nil)

            #expect(comp.description == "nil")
        }
    }
}
