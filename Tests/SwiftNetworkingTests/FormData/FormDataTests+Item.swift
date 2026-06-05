import Foundation
import Testing
@testable import SwiftNetworking

extension FormPayload {

    @Suite
    struct Item {

        @Test
        func `text item has content disposition header`() {

            let item = FormData.Item(
                name: "field",
                "hello"
            )

            #expect(item.headers.values(forKey: .contentDisposition) != nil)
        }

        @Test
        func `text item data is utf8 encoded value`() throws {

            let formData = FormData(
                [FormData.Item(
                    name: "field",
                    "hello"
                )],
                boundary: "b"
            )
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).contains("hello"))
        }

        @Test
        func `data item produces given bytes`() throws {

            let bytes = Data("content".utf8)
            let formData = FormData(
                [FormData.Item(
                    name: "file",
                    data: bytes
                )],
                boundary: "b"
            )
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).contains("content"))
        }

        @Test
        func `data item with mime type has content type header`() {

            let item = FormData.Item(
                name: "file",
                data: Data(),
                mimeType: .json
            )

            #expect(item.headers.values(forKey: .contentType)?.values == [ContentType.json.rawValue])
        }

        @Test
        func `data item without mime type defaults to octet stream`() {

            let item = FormData.Item(
                name: "file",
                data: Data()
            )

            #expect(item.headers.values(forKey: .contentType)?.values == [ContentType.octetStream.rawValue])
        }

        @Test
        func `file item without mime type defaults to octet stream`() {

            let item = FormData.Item(
                name: "file",
                fileURL: URL(filePath: "/tmp/photo")
            )

            #expect(item.headers.values(forKey: .contentType)?.values == [ContentType.octetStream.rawValue])
        }

        @Test
        func `encodable item encodes to json`() throws {

            let item = FormData.Item(
                name: "obj",
                content: SampleCodable(
                    id: 1,
                    name: "x"
                )
            )
            let formData = FormData(
                [item],
                boundary: "b"
            )
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).contains("\"id\""))
        }

        @Test
        func `json dict item encodes correctly`() throws {

            let item = FormData.Item(
                name: "data",
                content: ["mykey": "myval"] as [String: Any]
            )
            let formData = FormData(
                [item],
                boundary: "b"
            )
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).contains("mykey"))
        }

        @Test
        func `json dict invalid object throws`() {

            let item = FormData.Item(
                name: "bad",
                content: ["k": Data()] as [String: Any]
            )
            let formData = FormData(
                [item],
                boundary: "b"
            )

            #expect {
                try formData.body()
            } throws: { error in
                guard case SwiftNetworkingError.encoding(.invalidJSONObject) = error else {
                    return false
                }

                return true
            }
        }

        @Test
        func `json array item encodes correctly`() throws {

            let item = FormData.Item(
                name: "list",
                content: ["alpha", "beta"] as [Any]
            )
            let formData = FormData(
                [item],
                boundary: "b"
            )
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).contains("\"alpha\""))
        }
    }
}
