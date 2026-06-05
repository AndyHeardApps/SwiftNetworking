import Testing
@testable import SwiftNetworking

extension QueryParameters {

    @Suite
    struct Description {

        @Test
        func `item description`() {

            let item = Query.Item.string(
                key: "page",
                value: "1"
            )

            #expect(item.description.contains("page"))
        }

        @Test
        func `item flag description`() {

            let item = Query.Item.flag(key: "verbose")

            #expect(item.description.contains("verbose"))
        }

        @Test
        func `contains items`() {

            let query: Query = "a=1&b=2"

            #expect(query.description.contains("a"))
            #expect(query.description.contains("b"))
        }
    }
}
