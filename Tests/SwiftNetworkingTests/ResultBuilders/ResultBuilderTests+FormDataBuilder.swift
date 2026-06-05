import Foundation
import Testing
@testable import SwiftNetworking

func makeFormData(@FormDataBuilder _ content: () -> FormData) -> FormData {
    content()
}

extension `Result builders` {

    @Suite
    struct FormDataBuilder {

        @Test
        func `single item`() throws {

            let formData = makeFormData {
                FormData.Item(
                    name: "field",
                    "hello"
                )
            }.withBoundary("b")
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).contains("hello"))
        }

        @Test
        func `multiple items`() throws {

            let formData = makeFormData {
                FormData.Item(
                    name: "a",
                    "first"
                )
                FormData.Item(
                    name: "b",
                    "second"
                )
            }.withBoundary("b")
            let body = try #require(try formData.body())
            let text = String(
                decoding: body,
                as: UTF8.self
            )

            #expect(text.contains("first"))
            #expect(text.contains("second"))
        }

        @Test
        func `three items`() throws {

            let formData = makeFormData {
                FormData.Item(
                    name: "x",
                    "one"
                )
                FormData.Item(
                    name: "y",
                    "two"
                )
                FormData.Item(
                    name: "z",
                    "three"
                )
            }.withBoundary("b")
            let body = try #require(try formData.body())
            let text = String(
                decoding: body,
                as: UTF8.self
            )

            #expect(text.contains("one"))
            #expect(text.contains("two"))
            #expect(text.contains("three"))
        }

        @Test
        func `conditional true`() throws {

            let flag = true
            let formData = makeFormData {
                if flag {
                    FormData.Item(
                        name: "f",
                        "admin"
                    )
                } else {
                    FormData.Item(
                        name: "f",
                        "user"
                    )
                }
            }.withBoundary("b")
            let body = try #require(try formData.body())
            let text = String(
                decoding: body,
                as: UTF8.self
            )

            #expect(text.contains("admin"))
            #expect(!text.contains("user"))
        }

        @Test
        func `conditional false`() throws {

            let flag = false
            let formData = makeFormData {
                if flag {
                    FormData.Item(
                        name: "f",
                        "admin"
                    )
                } else {
                    FormData.Item(
                        name: "f",
                        "user"
                    )
                }
            }.withBoundary("b")
            let body = try #require(try formData.body())
            let text = String(
                decoding: body,
                as: UTF8.self
            )

            #expect(text.contains("user"))
            #expect(!text.contains("admin"))
        }

        @Test
        func `optional present`() throws {

            let value: String? = "present"
            let formData = makeFormData {
                if let value {
                    FormData.Item(
                        name: "f",
                        value
                    )
                }
            }.withBoundary("b")
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).contains("present"))
        }

        @Test
        func `optional absent`() throws {

            let value: String? = nil
            let formData = makeFormData {
                if let value {
                    FormData.Item(
                        name: "f",
                        value
                    )
                }
            }.withBoundary("b")
            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self) == "--b--\r\n")
        }

        @Test
        func `default boundary is generated`() throws {

            let formData = makeFormData {
                FormData.Item(
                    name: "field",
                    "hello"
                )
            }

            let boundary = try #require(
                formData.contentType.rawValue.components(separatedBy: "boundary=").last
            )
            #expect(boundary.hasPrefix("Boundary-"))

            let body = try #require(try formData.body())

            #expect(String(decoding: body, as: UTF8.self).hasPrefix("--\(boundary)\r\n"))
        }

        @Test
        func `array of single items via buildExpression`() throws {

            let items = [
                FormData.Item(name: "x", "one"),
                FormData.Item(name: "y", "two")
            ]
            let formData = makeFormData {
                for item in items {
                    item
                }
            }.withBoundary("b")
            let body = try #require(try formData.body())
            let text = String(decoding: body, as: UTF8.self)

            #expect(text.contains("one"))
            #expect(text.contains("two"))
        }

        @Test
        func `on request`() throws {

            try assertRequest {
                Endpoint().body(boundary: "b") {
                    FormData.Item(
                        name: "field",
                        "hello"
                    )
                }
            } expected: {
                $0.headers = [.contentType: "multipart/form-data; boundary=b"]
                $0.body = .formData(boundary: "b") {
                    FormData.Item(
                        name: "field",
                        "hello"
                    )
                }
            }
        }
    }
}
