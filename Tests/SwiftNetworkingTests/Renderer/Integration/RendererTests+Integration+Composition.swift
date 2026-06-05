import Testing
@testable import SwiftNetworking

extension RequestRendering.Integration {

    @Suite
    struct Composition {

        @Test
        func `nested request composes correctly`() throws {

            struct Inner: Request {

                var body: some Request {

                    Endpoint()
                        .method(.post)
                        .path("api")
                }
            }

            struct Outer: Request {

                var body: some Request {
                    Inner().path("users")
                }
            }

            try assertRequest {
                Outer()
            } expected: {
                $0.method = .post
                $0.path = "api/users"
            }
        }

        @Test
        func `configuration propagates into request body`() throws {

            var config = ConfigurationValues()
            config.rendererTestPath = "configured-path"

            try assertRequest(configuration: config) {
                RequestRendering.RendererConfigCapturingRequest()
            } expected: {
                $0.path = "configured-path"
            }
        }
    }
}
