import Testing
@testable import SwiftNetworking

extension HeaderFields {

    @Suite
    struct Initialization {

        @Test
        func `empty init`() {

            let headers = Headers()

            #expect(headers.headers.isEmpty)
        }

        @Test
        func `dict literal key type`() {

            let headers: Headers = [.accept: "application/json"]

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `dict literal string key`() {

            let headers: Headers = ["Accept": "application/json"]

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `array literal init`() {

            let headers: Headers = [(.accept, "application/json")]

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `sequence init`() {

            let header = Headers.Header(
                key: .accept,
                value: "application/json"
            )
            let headers = Headers([header])

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `builder init`() {

            let headers = Headers {
                Headers.Header(
                    key: .accept,
                    value: "application/json"
                )
            }

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `dictionary literal string protocol key`() {

            let key: String = "content-type"
            let value: String = "text/plain"
            let headers = Headers(dictionaryLiteral: (key, value))

            #expect(headers.values(forKey: .contentType) != nil)
        }
    }
}
