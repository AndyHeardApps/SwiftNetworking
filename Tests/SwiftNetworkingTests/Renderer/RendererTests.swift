import Testing
@testable import SwiftNetworking

@Suite
struct RequestRendering {}

// MARK: - Renderer config key
extension RequestRendering {

    enum RendererConfigKey: ConfigurationKey {

        // MARK: Static properties
        static let defaultValue: String = "default"
    }
}

// MARK: - Renderer config capturing request
extension RequestRendering {

    struct RendererConfigCapturingRequest: Request {

        // MARK: Properties
        @Config(\.rendererTestPath) var pathValue

        // MARK: Body
        var body: some Request {
            Endpoint().path(pathValue)
        }
    }
}

// MARK: - Configuration values
extension ConfigurationValues {

    var rendererTestPath: String {
        get { self[RequestRendering.RendererConfigKey.self] }
        set { self[RequestRendering.RendererConfigKey.self] = newValue }
    }
}
