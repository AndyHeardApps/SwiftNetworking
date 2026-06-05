import Testing
@testable import SwiftNetworking

extension QueryParameters {

    @Suite
    struct Item {

        @Test
        func `flag builder`() {

            let item = Query.Item.flag(key: "flag")

            #expect(item.key == "flag")
            #expect(item.values == nil)
        }

        @Test
        func `string builder`() {

            let item = Query.Item.string(
                key: "name",
                value: "alice"
            )

            #expect(item.key == "name")
            #expect(item.values == ["alice"])
        }

        @Test
        func `int builder`() {

            let item = Query.Item.int(
                key: "count",
                value: 42
            )

            #expect(item.key == "count")
            #expect(item.values == ["42"])
        }

        @Test
        func `double builder`() {

            let item = Query.Item.double(
                key: "ratio",
                value: 1.5
            )

            #expect(item.key == "ratio")
            #expect(item.values == ["1.5"])
        }

        @Test
        func `bool builder`() {

            let item = Query.Item.bool(
                key: "active",
                value: true
            )

            #expect(item.key == "active")
            #expect(item.values == ["true"])
        }

        @Test
        func `string sequence builder`() {

            let item = Query.Item.string(
                key: "tags",
                values: ["a", "b", "c"]
            )

            #expect(item.key == "tags")
            #expect(item.values == ["a", "b", "c"])
        }

        @Test
        func `int sequence builder`() {

            let item = Query.Item.int(
                key: "ids",
                values: [1, 2, 3]
            )

            #expect(item.key == "ids")
            #expect(item.values == ["1", "2", "3"])
        }

        @Test
        func `double sequence builder`() {

            let item = Query.Item.double(
                key: "scores",
                values: [1.1, 2.2, 3.3]
            )

            #expect(item.key == "scores")
            #expect(item.values?.count == 3)
        }

        @Test
        func `bool sequence builder`() {

            let item = Query.Item.bool(
                key: "flags",
                values: [true, false, true]
            )

            #expect(item.key == "flags")
            #expect(item.values == ["true", "false", "true"])
        }

        @Test
        func `string literal key value`() {

            let item: Query.Item = "key=value"

            #expect(item.key == "key")
            #expect(item.values == ["value"])
        }

        @Test
        func `string literal flag only`() {

            let item: Query.Item = "flag"

            #expect(item.key == "flag")
            #expect(item.values == nil)
        }

        @Test
        func `string literal empty`() {

            let item: Query.Item = "   "

            #expect(item.key == "")
            #expect(item.values == nil)
        }

        @Test
        func `query representable contains self`() {

            let item = Query.Item.string(
                key: "key",
                value: "value"
            )
            let items = Array(item.queryItems)

            #expect(items.count == 1)
            #expect(items.first == item)
        }
    }
}
