import Foundation
import Testing
@testable import SwiftNetworking

extension Body.Integration {

    @Suite
    struct JSON {

        @Test
        func `dictionary body sets JSON content type and encodes correctly`() throws {

            let dict: [String: Any] = ["key": "value"]

            try assertRequest {
                Endpoint().body(dict)
            } expected: {
                $0.headers = [.contentType: "application/json"]
                $0.body = .jsonObject { dict in
                    #expect(dict["key"] as? String == "value")
                }
            }
        }

        @Test
        func `array body sets JSON content type and encodes correctly`() throws {

            let arr: [Any] = ["a", "b"]

            try assertRequest {
                Endpoint().body(arr)
            } expected: {
                $0.headers = [.contentType: "application/json"]
                $0.body = .json(["a", "b"])
            }
        }

        @Test
        func `pretty printed encoding option is respected`() throws {

            let dict: [String: Any] = ["key": "value"]
            var config = ConfigurationValues()
            config.jsonEncodingOptions = .prettyPrinted

            try assertRequest(configuration: config) {
                Endpoint().body(dict)
            } expected: {
                $0.headers = [.contentType: "application/json"]
                $0.body = .jsonObject { dict in
                    #expect(dict["key"] as? String == "value")
                }
            }
        }
    }
}
