import Testing
@testable import SwiftNetworking

extension `Result builders` {

    @Suite
    struct QueryBuilder {

        @Test
        func `empty`() {

            let query = Query { }

            #expect(query.queryItems.isEmpty)
        }

        @Test
        func `single item`() {

            let query = Query {
                Query.Item.string(
                    key: "page",
                    value: "1"
                )
            }

            #expect(query.item(withKey: "page")?.values == ["1"])
        }

        @Test
        func `multiple items`() {

            let query = Query {
                Query.Item.string(
                    key: "page",
                    value: "1"
                )
                Query.Item.string(
                    key: "limit",
                    value: "10"
                )
            }

            #expect(query.item(withKey: "page")?.values == ["1"])
            #expect(query.item(withKey: "limit")?.values == ["10"])
        }

        @Test
        func `three items`() {

            let query = Query {
                Query.Item.string(
                    key: "a",
                    value: "1"
                )
                Query.Item.string(
                    key: "b",
                    value: "2"
                )
                Query.Item.string(
                    key: "c",
                    value: "3"
                )
            }

            #expect(query.item(withKey: "a")?.values == ["1"])
            #expect(query.item(withKey: "b")?.values == ["2"])
            #expect(query.item(withKey: "c")?.values == ["3"])
        }

        @Test
        func `conditional true`() {

            let flag = true
            let query = Query {
                if flag {
                    Query.Item.string(
                        key: "mode",
                        value: "admin"
                    )
                } else {
                    Query.Item.string(
                        key: "mode",
                        value: "user"
                    )
                }
            }

            #expect(query.item(withKey: "mode")?.values == ["admin"])
        }

        @Test
        func `conditional false`() {

            let flag = false
            let query = Query {
                if flag {
                    Query.Item.string(
                        key: "mode",
                        value: "admin"
                    )
                } else {
                    Query.Item.string(
                        key: "mode",
                        value: "user"
                    )
                }
            }

            #expect(query.item(withKey: "mode")?.values == ["user"])
        }

        @Test
        func `optional present`() {

            let value: String? = "1"
            let query = Query {
                if let value {
                    Query.Item.string(
                        key: "page",
                        value: value
                    )
                }
            }

            #expect(query.item(withKey: "page")?.values == ["1"])
        }

        @Test
        func `optional absent`() {

            let value: String? = nil
            let query = Query {
                if let value {
                    Query.Item.string(
                        key: "page",
                        value: value
                    )
                }
            }

            #expect(query.queryItems.isEmpty)
        }

        @Test
        func `on request`() throws {

            try assertRequest {
                Endpoint().query {
                    Query.Item.string(
                        key: "page",
                        value: "1"
                    )
                }
            } expected: {
                $0.query = "page=1"
            }
        }
    }
}
