import Testing
@testable import SwiftNetworking

extension QueryParameters {

    @Suite
    struct `Query representable` {

        @Test
        func `dictionary`() {

            let dict: [String: (any CustomStringConvertible)?] = ["key": "value"]
            let query = Query(dict.queryItems)

            #expect(query.item(withKey: "key")?.values == ["value"])
        }

        @Test
        func `string`() {

            let string = "key=value"
            let items = string.queryItems

            #expect(items.first?.key == "key")
            #expect(items.first?.values == ["value"])
        }

        @Test
        func `array`() {

            let arr: [(String, (any CustomStringConvertible)?)] = [("key", "value"), ("flag", nil)]
            let items = arr.queryItems
            let keyItem = items.first { $0.key == "key" }
            let flagItem = items.first { $0.key == "flag" }

            #expect(keyItem?.values == ["value"])
            #expect(flagItem?.values == nil)
        }
    }
}
