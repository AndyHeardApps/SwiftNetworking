import Testing
@testable import SwiftNetworking

extension `Result builders` {

    @Suite
    struct HeaderBuilder {

        @Test
        func `empty`() {

            let headers = Headers { }

            #expect(headers.headers.isEmpty)
        }

        @Test
        func `single header`() {

            let headers = Headers {
                Headers.Header(
                    key: .accept,
                    value: "application/json"
                )
            }

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `multiple headers`() {

            let headers = Headers {
                Headers.Header(
                    key: .accept,
                    value: "application/json"
                )
                Headers.Header(
                    key: .contentType,
                    value: "text/plain"
                )
            }

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
            #expect(headers.values(forKey: .contentType)?.values == ["text/plain"])
        }

        @Test
        func `three headers`() {

            let headers = Headers {
                Headers.Header(
                    key: .accept,
                    value: "application/json"
                )
                Headers.Header(
                    key: .contentType,
                    value: "text/plain"
                )
                Headers.Header(
                    key: .authorization,
                    value: "Bearer token"
                )
            }

            #expect(headers.values(forKey: .accept) != nil)
            #expect(headers.values(forKey: .contentType) != nil)
            #expect(headers.values(forKey: .authorization) != nil)
        }

        @Test
        func `conditional true`() {

            let flag = true
            let headers = Headers {
                if flag {
                    Headers.Header(
                        key: .accept,
                        value: "application/json"
                    )
                } else {
                    Headers.Header(
                        key: .accept,
                        value: "text/plain"
                    )
                }
            }

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `conditional false`() {

            let flag = false
            let headers = Headers {
                if flag {
                    Headers.Header(
                        key: .accept,
                        value: "application/json"
                    )
                } else {
                    Headers.Header(
                        key: .accept,
                        value: "text/plain"
                    )
                }
            }

            #expect(headers.values(forKey: .accept)?.values == ["text/plain"])
        }

        @Test
        func `optional present`() {

            let value: String? = "application/json"
            let headers = Headers {
                if let value {
                    Headers.Header(
                        key: .accept,
                        value: value
                    )
                }
            }

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
        }

        @Test
        func `optional absent`() {

            let value: String? = nil
            let headers = Headers {
                if let value {
                    Headers.Header(
                        key: .accept,
                        value: value
                    )
                }
            }

            #expect(headers.headers.isEmpty)
        }

        @Test
        func `on request`() throws {

            try assertRequest {
                Endpoint().headers {
                    Headers.Header(
                        key: .accept,
                        value: "application/json"
                    )
                }
            } expected: {
                $0.headers = [.accept: "application/json"]
            }
        }
    }
}
