import Testing
@testable import SwiftNetworking

extension QueryParameters {

    @Suite
    struct Initialization {

        @Test
        func `empty init`() {

            let query = Query()

            #expect(query.queryItems.isEmpty)
        }

        @Test
        func `string literal single item`() {

            let query: Query = "key=value"

            #expect(query.item(withKey: "key")?.values == ["value"])
        }

        @Test
        func `string literal multiple items`() {

            let query: Query = "key1=val1&key2=val2"

            #expect(query.item(withKey: "key1")?.values == ["val1"])
            #expect(query.item(withKey: "key2")?.values == ["val2"])
        }

        @Test
        func `string literal flag item`() {

            let query: Query = "flag"

            #expect(query.item(withKey: "flag")?.values == nil)
        }

        @Test
        func `dict literal init`() {

            let query: Query = ["key": "value"]

            #expect(query.item(withKey: "key")?.values == ["value"])
        }

        @Test
        func `sequence init`() {

            let items = [Query.Item.string(
                key: "key",
                value: "value"
            )]
            let query = Query(items)

            #expect(query.item(withKey: "key")?.values == ["value"])
        }

        @Test
        func `builder init`() {

            let query = Query {
                Query.Item.string(
                    key: "page",
                    value: "1"
                )
            }

            #expect(query.item(withKey: "page")?.values == ["1"])
        }

        @Test
        func `array literal init`() {

            let query: Query = [("page", "1"), ("limit", "10")]

            #expect(query.item(withKey: "page")?.values == ["1"])
            #expect(query.item(withKey: "limit")?.values == ["10"])
        }

        @Test
        func `array literal init with nil value`() {

            let query: Query = [("flag", nil)]

            #expect(query.item(withKey: "flag")?.values == nil)
        }
    }
}
