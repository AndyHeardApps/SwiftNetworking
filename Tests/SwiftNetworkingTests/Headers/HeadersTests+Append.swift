import Testing
@testable import SwiftNetworking

extension HeaderFields {

    @Suite
    struct Append {

        @Test
        func `mutating`() {

            var headers = Headers()
            headers.append(
                key: .accept,
                value: "application/json"
            )

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `non mutating`() {

            let original = Headers()
            let updated = original.appending(
                key: .accept,
                value: "application/json"
            )

            #expect(original.values(forKey: .accept) == nil)
            #expect(updated.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `multiple values accumulates`() {

            var headers = Headers()
            headers.append(
                key: .accept,
                value: "application/json"
            )
            headers.append(
                key: .accept,
                value: "text/plain"
            )

            #expect(headers.values(forKey: .accept)?.values == ["application/json", "text/plain"])
        }

        @Test
        func `values mutating`() {

            var headers = Headers()
            headers.append(values: [
                (key: .accept, value: "application/json"),
                (key: .contentType, value: "text/plain")
            ])

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
            #expect(headers.values(forKey: .contentType)?.values == ["text/plain"])
        }

        @Test
        func `values non mutating`() {

            let original = Headers()
            let updated = original.appending(values: [(key: .accept, value: "application/json")])

            #expect(original.values(forKey: .accept) == nil)
            #expect(updated.values(forKey: .accept)?.values == ["application/json"])
        }
    }
}
