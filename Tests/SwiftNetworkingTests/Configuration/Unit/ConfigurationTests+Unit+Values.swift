import Testing
@testable import SwiftNetworking

extension Configuration.Unit {

    @Suite
    struct Values {

        @Test
        func `default value when not set`() {

            let values = ConfigurationValues()

            #expect(values[Configuration.ConfigTestStringKey.self] == "default")
            #expect(values[Configuration.ConfigTestIntKey.self] == 0)
        }

        @Test
        func `set via key type`() {

            var values = ConfigurationValues()
            values[Configuration.ConfigTestStringKey.self] = "hello"

            #expect(values[Configuration.ConfigTestStringKey.self] == "hello")
        }

        @Test
        func `set via key path`() {

            var values = ConfigurationValues()
            values[keyPath: \.configTestString] = "hello"

            #expect(values[Configuration.ConfigTestStringKey.self] == "hello")
        }

        @Test
        func `multiple keys are independent`() {

            var values = ConfigurationValues()
            values[Configuration.ConfigTestStringKey.self] = "text"
            values[Configuration.ConfigTestIntKey.self] = 42

            #expect(values[Configuration.ConfigTestStringKey.self] == "text")
            #expect(values[Configuration.ConfigTestIntKey.self] == 42)
        }

        @Test
        func `description contains stored values`() {

            var config = ConfigurationValues()
            config.configTestString = "hello"
            let desc = config.description

            #expect(desc.contains("hello"))
            #expect(desc.contains("ConfigurationValues"))
        }
    }
}
