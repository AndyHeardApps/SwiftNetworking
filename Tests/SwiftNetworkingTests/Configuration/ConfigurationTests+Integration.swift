import Testing
@testable import SwiftNetworking

extension Configuration {

    @Suite
    struct Integration {

        @Test
        func `default config produces default path`() throws {

            try assertRequest {
                ConfigCapturingRequest()
            } expected: {
                $0.path = "default"
            }
        }

        @Test
        func `config propagates into request body`() throws {

            var config = ConfigurationValues()
            config.configTestString = "hello"

            try assertRequest(configuration: config) {
                ConfigCapturingRequest()
            } expected: {
                $0.path = "hello"
            }
        }

        @Test
        func `config via key path subscript`() throws {

            var config = ConfigurationValues()
            config[keyPath: \.configTestString] = "via-keypath"

            try assertRequest(configuration: config) {
                ConfigCapturingRequest()
            } expected: {
                $0.path = "via-keypath"
            }
        }

        @Test
        func `multiple config keys propagate independently`() throws {

            var config = ConfigurationValues()
            config.configTestString = "hello"
            config.configTestInt = 42

            try assertRequest(configuration: config) {
                MultiConfigCapturingRequest()
            } expected: {
                $0.path = "hello"
                $0.query = "count=42"
            }
        }

        @Test
        func `key type configuration modifier`() throws {

            try assertRequest {
                ConfigCapturingRequest().configuration(
                    ConfigTestStringKey.self,
                    value: "public-api"
                )
            } expected: {
                $0.path = "public-api"
            }
        }

        @Test
        func `key path configuration modifier`() throws {

            try assertRequest {
                ConfigCapturingRequest().configuration(
                    \.configTestString,
                    value: "keypath-api"
                )
            } expected: {
                $0.path = "keypath-api"
            }
        }
    }
}
