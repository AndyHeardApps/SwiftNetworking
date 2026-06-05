import Testing
@testable import SwiftNetworking

extension FullRequest.Integration {

    @Suite
    struct Accumulation {

        @Test
        func `three path segments`() throws {

            try assertRequest {
                Endpoint()
                    .path("a")
                    .path("b")
                    .path("c")
            } expected: {
                $0.path = "a/b/c"
            }
        }

        @Test
        func `three header sets`() throws {

            try assertRequest {
                Endpoint()
                    .headers([.accept: "application/json"] as Headers)
                    .headers([.contentType: "text/plain"] as Headers)
                    .headers([.authorization: "Bearer token"] as Headers)
            } expected: {
                $0.headers = [
                    .accept: "application/json",
                    .contentType: "text/plain",
                    .authorization: "Bearer token"
                ]
            }
        }

        @Test
        func `three query parameters`() throws {

            try assertRequest {
                Endpoint()
                    .query(Query.Item.string(
                        key: "a",
                        value: "1"
                    ))
                    .query(Query.Item.string(
                        key: "b",
                        value: "2"
                    ))
                    .query(Query.Item.string(
                        key: "c",
                        value: "3"
                    ))
            } expected: {
                $0.query = "a=1&b=2&c=3"
            }
        }
    }
}
