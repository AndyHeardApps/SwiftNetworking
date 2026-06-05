import Testing
@testable import SwiftNetworking

@Suite
struct Configuration {}

// MARK: - Config test string key
extension Configuration {

    enum ConfigTestStringKey: ConfigurationKey {

        // MARK: Static properties
        static let defaultValue: String = "default"
    }
}

// MARK: - Config test int key
extension Configuration {

    enum ConfigTestIntKey: ConfigurationKey {

        // MARK: Static properties
        static let defaultValue: Int = 0
    }
}

// MARK: - Config capturing request
extension Configuration {

    struct ConfigCapturingRequest: Request {

        // MARK: Properties
        @Config(\.configTestString) var value

        // MARK: Body
        var body: some Request {
            Endpoint().path(value)
        }
    }
}

// MARK: - Multi config capturing request
extension Configuration {

    struct MultiConfigCapturingRequest: Request {

        // MARK: Properties
        @Config(\.configTestString) var stringValue
        @Config(\.configTestInt) var intValue

        // MARK: Body
        var body: some Request {

            Endpoint()
                .path(stringValue)
                .query(Query.Item.string(
                    key: "count",
                    value: String(intValue)
                ))
        }
    }
}

// MARK: - Configuration values
extension ConfigurationValues {

    var configTestString: String {
        get { self[Configuration.ConfigTestStringKey.self] }
        set { self[Configuration.ConfigTestStringKey.self] = newValue }
    }

    var configTestInt: Int {
        get { self[Configuration.ConfigTestIntKey.self] }
        set { self[Configuration.ConfigTestIntKey.self] = newValue }
    }
}
