@testable import SwiftNetworking

func build(
    _ request: consuming some Request,
    configuration: ConfigurationValues = .init()
) throws -> ConcreteRequest {

    let renderer = Renderer()
    let node = renderer.render(
        request,
        configuration: configuration
    )
    return try renderer.buildRequest(from: node)
}
