import Testing
@testable import SwiftNetworking

extension RequestRendering.Integration {

    @Suite
    struct Accumulation {

        @Test
        func `headers accumulate`() throws {

            try assertRequest {
                Endpoint()
                    .headers([.accept: "application/json"] as Headers)
                    .headers([.contentType: "text/plain"] as Headers)
            } expected: {
                $0.headers = [.accept: "application/json", .contentType: "text/plain"]
            }
        }

        @Test
        func `paths accumulate`() throws {

            try assertRequest {
                Endpoint().path("users").path("profile")
            } expected: {
                $0.path = "users/profile"
            }
        }

        @Test
        func `query items accumulate`() throws {

            try assertRequest {
                Endpoint()
                    .query(Query.Item.string(
                        key: "page",
                        value: "1"
                    ))
                    .query(Query.Item.string(
                        key: "limit",
                        value: "10"
                    ))
            } expected: {
                $0.query = "page=1&limit=10"
            }
        }
    }
}
