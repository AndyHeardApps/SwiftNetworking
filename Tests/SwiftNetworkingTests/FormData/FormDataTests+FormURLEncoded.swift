import Foundation
import Testing
@testable import SwiftNetworking

extension FormPayload {

    @Suite
    struct FormURLEncoding {

        @Test
        func `content type is form url encoded`() {

            let encoded = FormURLEncoded(Query([Query.Item.string(
                key: "k",
                value: "v"
            )]))

            #expect(encoded.contentType.rawValue.contains("form-urlencoded"))
        }

        @Test
        func `encodes key value pair`() throws {

            let encoded = FormURLEncoded(Query([Query.Item.string(
                key: "key",
                value: "value"
            )]))
            let body = try #require(try encoded.body())

            #expect(String(decoding: body, as: UTF8.self) == "key=value")
        }

        @Test
        func `multiple pairs joined with ampersand`() throws {

            let encoded = FormURLEncoded(Query([
                Query.Item.string(
                    key: "a",
                    value: "1"
                ),
                Query.Item.string(
                    key: "b",
                    value: "2"
                ),
            ]))
            let body = try #require(try encoded.body())

            #expect(String(decoding: body, as: UTF8.self) == "a=1&b=2")
        }

        @Test
        func `special characters are percent encoded`() throws {

            let encoded = FormURLEncoded(Query([Query.Item.string(
                key: "q",
                value: "hello world"
            )]))
            let body = try #require(try encoded.body())

            #expect(String(decoding: body, as: UTF8.self) == "q=hello%20world")
        }

        @Test
        func `empty query returns nil body`() throws {

            let encoded = FormURLEncoded(Query([]))
            let body = try encoded.body()

            #expect(body == nil)
        }

        @Test
        func `dictionary literal init`() throws {

            let encoded: FormURLEncoded = ["key": "val"]
            let body = try #require(try encoded.body())

            #expect(String(decoding: body, as: UTF8.self) == "key=val")
        }

        @Test
        func `query builder init`() throws {

            let encoded = FormURLEncoded {
                Query.Item.string(key: "q", value: "search")
            }
            let body = try #require(try encoded.body())

            #expect(String(decoding: body, as: UTF8.self) == "q=search")
        }

        @Test
        func `array literal init`() throws {

            let encoded: FormURLEncoded = [("x", "1"), ("y", nil)]
            let body = try #require(try encoded.body())

            #expect(String(decoding: body, as: UTF8.self).contains("x=1"))
        }

        @Test
        func `string literal init`() throws {

            let encoded: FormURLEncoded = "preset=value"
            let body = try #require(try encoded.body())

            #expect(String(decoding: body, as: UTF8.self).contains("preset"))
        }

        @Test
        func `description`() {

            let encoded = FormURLEncoded(Query([Query.Item.string(key: "k", value: "v")]))
            #expect(!encoded.description.isEmpty)
        }

        @Test
        func `on request sets content type header`() throws {

            let encoded = FormURLEncoded(Query([Query.Item.string(
                key: "k",
                value: "v"
            )]))
            try assertRequest {
                Endpoint().body(encoded)
            } expected: {
                $0.headers = [.contentType: "application/x-www-form-urlencoded"]
                $0.body = .string("k=v")
            }
        }
    }
}
