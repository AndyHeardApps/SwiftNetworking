import Foundation
import Testing
@testable import SwiftNetworking

extension `Response pipeline` {

    @Suite
    struct Decoders {

        @Test
        func `DataResponse passes bytes through with status and headers`() throws {

            let data = Data("hello".utf8)
            let response = try decode(
                DataResponse(),
                data: data,
                statusCode: .created,
                headers: ["X-Test": "value"]
            )

            #expect(response.content == data)
            #expect(response.statusCode == .created)
            #expect(response.headers.values(forKey: "X-Test")?.values == ["value"])
        }

        @Test
        func `VoidResponse discards content but keeps status`() throws {

            let response = try decode(
                VoidResponse(),
                data: Data("ignored".utf8),
                statusCode: .noContent
            )

            #expect(response.statusCode == .noContent)
        }

        @Test
        func `DecodableResponse decodes valid JSON`() throws {

            let data = try `Response pipeline`.itemData(
                id: 9,
                name: "nine"
            )
            let response = try decode(
                DecodingResponseModifier<`Response pipeline`.Item>(),
                data: data,
                statusCode: .ok
            )

            #expect(response.content == `Response pipeline`.Item(id: 9, name: "nine"))
            #expect(response.statusCode == .ok)
        }

        @Test
        func `DecodableResponse wraps malformed JSON as decoding error`() throws {

            let data = Data("not json".utf8)

            #expect {
                try decode(
                    DecodingResponseModifier<`Response pipeline`.Item>(),
                    data: data
                )
            } throws: { error in
                guard case SwiftNetworkingError.decoding(.swiftDecodingError) = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `DecodableResponse uses jsonDecoder from configuration`() throws {

            struct SnakeItem: Decodable, Equatable {

                let itemId: Int
            }

            let snakeDecoder = JSONDecoder()
            snakeDecoder.keyDecodingStrategy = .convertFromSnakeCase
            var configuration = ConfigurationValues()
            configuration.jsonDecoder = snakeDecoder

            let data = Data(#"{"item_id": 5}"#.utf8)
            let response = try decode(
                DecodingResponseModifier<SnakeItem>(),
                data: data,
                configuration: configuration
            )

            #expect(response.content == SnakeItem(itemId: 5))
        }

        @Test
        func `StringResponse decodes UTF-8 bytes into a string`() throws {

            let response = try decode(
                StringResponse(encoding: .utf8),
                data: Data("hello world".utf8),
                statusCode: .ok
            )

            #expect(response.content == "hello world")
            #expect(response.statusCode == .ok)
        }

        @Test
        func `StringResponse throws for bytes invalid in the chosen encoding`() {

            let invalidASCII = Data([0xFF, 0xFE])

            #expect {
                try decode(
                    StringResponse(encoding: .ascii),
                    data: invalidASCII
                )
            } throws: { error in
                guard case SwiftNetworkingError.decoding(.invalidStringEncoding(.ascii)) = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `DecodableResponse throws a clear noContent error for an empty body`() {

            #expect {
                try decode(
                    DecodingResponseModifier<`Response pipeline`.Item>(),
                    data: Data(),
                    statusCode: .noContent
                )
            } throws: { error in
                guard case SwiftNetworkingError.decoding(.noContent(.noContent)) = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `OptionalDecodingResponseModifier returns nil for an empty body`() throws {

            let response = try decode(
                OptionalDecodingResponseModifier<`Response pipeline`.Item>(),
                data: Data(),
                statusCode: .noContent
            )

            #expect(response.content == nil)
            #expect(response.statusCode == .noContent)
        }

        @Test
        func `OptionalDecodingResponseModifier decodes a non-empty body`() throws {

            let data = try `Response pipeline`.itemData(
                id: 3,
                name: "three"
            )
            let response = try decode(
                OptionalDecodingResponseModifier<`Response pipeline`.Item>(),
                data: data
            )

            #expect(response.content == `Response pipeline`.Item(id: 3, name: "three"))
        }

        // MARK: - Descriptions

        @Test
        func `decodeVoid extension method`() throws {

            let decoder = try buildDecoder(Endpoint().decodeVoid())
            let response = try decoder.modify(
                Response(statusCode: .noContent, headers: [:], content: Data())
            )
            #expect(response.statusCode == .noContent)
        }

        @Test
        func `decodeString extension method`() throws {

            let decoder = try buildDecoder(Endpoint().decodeString())
            let response = try decoder.modify(
                Response(statusCode: .ok, headers: [:], content: Data("hello".utf8))
            )
            #expect(response.content == "hello")
        }

        @Test
        func `QueryRepresentation description`() {

            var query = Query()
            query.append(key: "page", value: "1")
            #expect(!query.description.isEmpty)
        }

        @Test
        func `DataResponse description`() {
            #expect(DataResponse().description == "DataResponse")
        }

        @Test
        func `DataResponse static data property`() {
            #expect(DataResponse.data.description == "DataResponse")
        }

        @Test
        func `VoidResponse description`() {
            #expect(VoidResponse().description == "VoidResponse")
        }

        @Test
        func `StringResponse description`() {
            let desc = StringResponse(encoding: .utf8).description
            #expect(desc.contains("StringResponse"))
        }

        @Test
        func `OptionalDecodingResponseModifier description`() {
            let desc = OptionalDecodingResponseModifier<`Response pipeline`.Item>().description
            #expect(desc.contains("OptionalDecodingResponseModifier"))
        }

        @Test
        func `Response description`() {
            let response = Response(
                statusCode: .ok,
                headers: [:],
                content: Data("hello".utf8)
            )
            let desc = response.description
            #expect(desc.contains("Response"))
            #expect(desc.contains("200"))
        }

        @Test
        func `decodeOptional on request`() throws {

            let decoder = try buildDecoder(
                Endpoint().decodeOptional(`Response pipeline`.Item.self)
            )
            let response = try decoder.modify(
                Response(statusCode: .noContent, headers: [:], content: Data())
            )
            #expect(response.content == nil)
        }

        @Test
        func `OptionalDecodingResponseModifier wraps malformed JSON as decoding error`() {

            let data = Data("not json".utf8)

            #expect {
                try decode(
                    OptionalDecodingResponseModifier<`Response pipeline`.Item>(),
                    data: data
                )
            } throws: { error in
                guard case SwiftNetworkingError.decoding(.swiftDecodingError) = error else {
                    return false
                }

                return true
            }
        }
    }
}
