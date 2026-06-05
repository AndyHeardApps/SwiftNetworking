import Testing
@testable import SwiftNetworking

extension QueryParameters {

    @Suite
    struct Mutation {

        @Test
        func `append mutating with value`() {

            var query = Query()
            query.append(
                key: "key",
                value: "value"
            )

            #expect(query.item(withKey: "key")?.values == ["value"])
        }

        @Test
        func `append mutating no value`() {

            var query = Query()
            query.append(key: "flag")

            #expect(query.item(withKey: "flag")?.values == nil)
        }

        @Test
        func `appending non mutating`() {

            let original = Query()
            let updated = original.appending(
                key: "key",
                value: "value"
            )

            #expect(original.item(withKey: "key") == nil)
            #expect(updated.item(withKey: "key")?.values == ["value"])
        }

        @Test
        func `appending existing key accumulates values`() {

            var query = Query()
            query.append(
                key: "key",
                value: "first"
            )
            query.append(
                key: "key",
                value: "second"
            )

            #expect(query.item(withKey: "key")?.values == ["first", "second"])
        }

        @Test
        func `remove mutating`() {

            var query: Query = "key=value"
            let removed = query.remove(key: "key")

            #expect(removed?.values == ["value"])
            #expect(query.item(withKey: "key") == nil)
        }

        @Test
        func `removing non mutating`() {

            let original: Query = "key=value"
            let updated = original.removing(key: "key")

            #expect(original.item(withKey: "key")?.values == ["value"])
            #expect(updated.item(withKey: "key") == nil)
        }

        @Test
        func `item with key returns nil when absent`() {

            let query = Query()

            #expect(query.item(withKey: "missing") == nil)
        }

        @Test
        func `plus operator`() {

            let lhs: Query = "key1=val1"
            let rhs: Query = "key2=val2"
            let combined = lhs + rhs

            #expect(combined.item(withKey: "key1")?.values == ["val1"])
            #expect(combined.item(withKey: "key2")?.values == ["val2"])
        }

        @Test
        func `plus operator accumulates duplicate keys`() {

            let lhs: Query = "key=first"
            let rhs: Query = "key=second"
            let combined = lhs + rhs

            #expect(combined.item(withKey: "key")?.values == ["first", "second"])
        }

        @Test
        func `sequence conformance`() {

            let query: Query = "key=value"
            let items = Array(query)

            #expect(items.count == 1)
            #expect(items.first?.key == "key")
        }
    }
}
