import Foundation
import Testing
@testable import SwiftNetworking

extension FormPayload {

    @Suite
    struct Body {

        @Test
        func `content type includes boundary`() {

            let formData = FormData(
                [],
                boundary: "abc123"
            )

            #expect(formData.contentType.rawValue.contains("abc123"))
        }

        @Test
        func `body starts with opening boundary line`() throws {

            let formData = FormData(
                [FormData.Item(
                    name: "f",
                    "v"
                )],
                boundary: "test"
            )
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).hasPrefix("--test\r\n"))
        }

        @Test
        func `body ends with closing boundary line`() throws {

            let formData = FormData(
                [FormData.Item(
                    name: "f",
                    "v"
                )],
                boundary: "test"
            )
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).hasSuffix("--test--\r\n"))
        }

        @Test
        func `default boundary is non-empty and used in body`() throws {

            let formData = FormData([FormData.Item(
                name: "f",
                "v"
            )])
            let boundary = try #require(
                formData.contentType.rawValue.components(separatedBy: "boundary=").last
            )
            #expect(boundary.hasPrefix("Boundary-"))

            let body = try #require(try formData.body())
            let text = String(
                decoding: body,
                as: UTF8.self
            )
            #expect(text.hasPrefix("--\(boundary)\r\n"))
            #expect(text.hasSuffix("--\(boundary)--\r\n"))
        }

        @Test
        func `withBoundary updates content type`() {

            let formData = FormData(
                [],
                boundary: "old"
            ).withBoundary("new")

            #expect(formData.contentType.rawValue.contains("new"))
            #expect(!formData.contentType.rawValue.contains("old"))
        }

        @Test
        func `multiple items all appear in body`() throws {

            let formData = FormData(
                [
                    FormData.Item(
                        name: "a",
                        "first"
                    ),
                    FormData.Item(
                        name: "b",
                        "second"
                    ),
                ],
                boundary: "b"
            )
            let body = try #require(try formData.body())
            let text = String(
                decoding: body,
                as: UTF8.self
            )

            #expect(text.contains("first"))
            #expect(text.contains("second"))
        }

        @Test
        func `on request sets multipart content type header`() throws {

            try assertRequest {
                Endpoint().body(FormData(
                    [FormData.Item(
                        name: "f",
                        "v"
                    )],
                    boundary: "b"
                ))
            } expected: {
                $0.headers = [.contentType: "multipart/form-data; boundary=b"]
                $0.body = .formData(boundary: "b") {
                    FormData.Item(
                        name: "f",
                        "v"
                    )
                }
            }
        }
    }
}
