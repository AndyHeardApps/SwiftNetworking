import Foundation
import Testing
@testable import SwiftNetworking

extension Body {

    @Suite
    struct Unit {

        @Test
        func `plain text body content type`() {

            #expect(PlainTextBody().contentType == .textPlain)
        }

        @Test
        func `plain text body encodes to utf8`() throws {

            let data = try PlainTextBody().body()

            #expect(data == "hello".data(using: .utf8))
        }

        @Test
        func `nil body returns nil data`() throws {

            let data = try NilBody().body()

            #expect(data == nil)
        }

        @Test
        func `invalid JSON dictionary throws`() {

            #expect {
                _ = try build(Endpoint().body(["bad": Data()] as [String: Any]))
            } throws: { error in
                guard case SwiftNetworkingError.encoding(.invalidJSONObject) = error else {
                    return false
                }

                return true
            }
        }

        // MARK: - Descriptions

        @Test
        func `json dictionary body description`() {

            let body = JSON(["key": "value"] as [String: String])
            let desc = body.description
            #expect(desc.contains("JSON"))
        }

        @Test
        func `encodable json body description`() {

            let body = EncodableJSON("test-payload")
            let desc = body.description
            #expect(desc.contains("JSON"))
        }

        @Test
        func `encodable encoding error propagates`() {

            #expect {
                _ = try build(Endpoint().body(AlwaysFailsEncoding()))
            } throws: { error in
                guard case SwiftNetworkingError.encoding(.swiftEncodingError) = error else {
                    return false
                }

                return true
            }
        }
    }
}
