import Testing
@testable import SwiftNetworking

extension Configuration.Unit {

    @Suite
    struct Storage {

        @Test
        func `withValue sets current for operation duration`() {

            var config = ConfigurationValues()
            config[Configuration.ConfigTestStringKey.self] = "inside"
            let captured = ConfigurationStorage.withValue(config) {
                ConfigurationStorage.current[Configuration.ConfigTestStringKey.self]
            }

            #expect(captured == "inside")
        }

        @Test
        func `withValue restores value after operation`() {

            var config = ConfigurationValues()
            config[Configuration.ConfigTestStringKey.self] = "inside"
            ConfigurationStorage.withValue(config) { }

            #expect(ConfigurationStorage.current[Configuration.ConfigTestStringKey.self] == "default")
        }

        @Test
        func `nested withValue uses innermost value`() {

            var outer = ConfigurationValues()
            outer[Configuration.ConfigTestStringKey.self] = "outer"
            var inner = ConfigurationValues()
            inner[Configuration.ConfigTestStringKey.self] = "inner"
            let result = ConfigurationStorage.withValue(outer) {
                ConfigurationStorage.withValue(inner) {
                    ConfigurationStorage.current[Configuration.ConfigTestStringKey.self]
                }
            }

            #expect(result == "inner")
        }

        @Test
        func `withValue returns the operation result`() {

            let result = ConfigurationStorage.withValue(ConfigurationValues()) { 42 }

            #expect(result == 42)
        }
    }
}
