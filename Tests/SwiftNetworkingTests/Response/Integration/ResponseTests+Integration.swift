import Foundation
import Testing
@testable import SwiftNetworking

extension `Response pipeline` {

    @Suite
    struct Integration {

        @Test
        func `typed struct decodes to its content type`() throws {

            let decoder = try buildDecoder(TypedRequest())
            let response = try decode(
                decoder,
                data: try `Response pipeline`.itemData(
                    id: 1,
                    name: "one"
                )
            )
            let item: `Response pipeline`.Item = response.content

            #expect(item == `Response pipeline`.Item(id: 1, name: "one"))
        }

        @Test
        func `modifiers after decode preserve the content type`() throws {

            let request = TypedRequest()
                .path("v1")
                .method(.post)

            let decoder = try buildDecoder(request)
            let response = try decode(
                decoder,
                data: try `Response pipeline`.itemData(
                    id: 2,
                    name: "two"
                )
            )
            let item: `Response pipeline`.Item = response.content

            #expect(item == `Response pipeline`.Item(id: 2, name: "two"))
        }

        @Test
        func `inline decode on a value decodes to the content type`() throws {

            let request = Endpoint()
                .path("x")
                .decode(`Response pipeline`.Item.self)

            let decoder = try buildDecoder(request)
            let response = try decode(
                decoder,
                data: try `Response pipeline`.itemData(
                    id: 3,
                    name: "three"
                )
            )
            let item: `Response pipeline`.Item = response.content

            #expect(item == `Response pipeline`.Item(id: 3, name: "three"))
        }

        @Test
        func `decode before modifiers preserves the content type`() throws {

            let request = Endpoint()
                .decode(`Response pipeline`.Item.self)
                .path("y")

            let decoder = try buildDecoder(request)
            let response = try decode(
                decoder,
                data: try `Response pipeline`.itemData(
                    id: 4,
                    name: "four"
                )
            )
            let item: `Response pipeline`.Item = response.content

            #expect(item == `Response pipeline`.Item(id: 4, name: "four"))
        }

        @Test
        func `plain request defaults to Data content`() throws {

            let request = Endpoint()
                .path("z")

            let decoder = try buildDecoder(request)
            let payload = Data("raw".utf8)
            let response = try decode(
                decoder,
                data: payload,
                statusCode: .ok,
                headers: ["X-H": "1"]
            )
            let bytes: Data = response.content

            #expect(bytes == payload)
            #expect(response.headers.values(forKey: "X-H")?.values == ["1"])
        }

        @Test
        func `configuration flows into the decoder at decode time`() throws {

            struct SnakeItem: Decodable, Equatable {

                let itemId: Int
            }

            let snakeDecoder = JSONDecoder()
            snakeDecoder.keyDecodingStrategy = .convertFromSnakeCase
            var configuration = ConfigurationValues()
            configuration.jsonDecoder = snakeDecoder

            let request = Endpoint()
                .decode(SnakeItem.self)

            let decoder = try buildDecoder(request)
            let response = try decode(
                decoder,
                data: Data(#"{"item_id": 8}"#.utf8),
                configuration: configuration
            )

            #expect(response.content == SnakeItem(itemId: 8))
        }

        @Test
        func `status and headers flow through to the response`() throws {

            let decoder = try buildDecoder(TypedRequest())
            let response = try decode(
                decoder,
                data: try `Response pipeline`.itemData(),
                statusCode: .multiStatus,
                headers: ["X-Trace": "abc"]
            )

            #expect(response.statusCode == .multiStatus)
            #expect(response.headers.values(forKey: "X-Trace")?.values == ["abc"])
        }
    }
}
