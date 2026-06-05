import Foundation
import Testing
@testable import SwiftNetworking

extension Body.Integration {

    @Suite
    struct EncodableJSON {

        @Test
        func `encodable body sets JSON content type and encodes correctly`() throws {

            let item = Body.Item(
                id: 42,
                name: "swift"
            )

            try assertRequest {
                Endpoint().body(item)
            } expected: {
                $0.headers = [.contentType: "application/json"]
                $0.body = .json(item)
            }
        }

        @Test
        func `custom JSON encoder is used`() throws {

            let encoder = JSONEncoder()
            encoder.keyEncodingStrategy = .convertToSnakeCase
            var config = ConfigurationValues()
            config.jsonEncoder = encoder

            try assertRequest(configuration: config) {
                Endpoint().body(Body.CamelCaseItem(camelCaseProperty: "test"))
            } expected: {
                $0.headers = [.contentType: "application/json"]
                $0.body = .jsonObject { dict in
                    #expect(dict["camel_case_property"] as? String == "test")
                    #expect(dict["camelCaseProperty"] == nil)
                }
            }
        }
    }
}
