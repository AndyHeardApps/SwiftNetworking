import Testing
@testable import SwiftNetworking

extension FullRequest {

    @Suite
    struct Integration {

        @Test
        func `endpoint with base url`() throws {

            let baseURL = BaseURL(
                scheme: "https",
                host: "example.com"
            )

            try assertRequest {
                Endpoint(baseURL)
            } expected: {
                $0.url = baseURL
            }
        }

        @Test
        func `endpoint with base url and modifiers`() throws {

            let baseURL = BaseURL(
                scheme: "https",
                host: "example.com"
            )

            try assertRequest {
                Endpoint(baseURL)
                    .method(.delete)
                    .path("resource/123")
            } expected: {
                $0.url = baseURL
                $0.method = .delete
                $0.path = "resource/123"
            }
        }

        @Test
        func `all modifiers compose correctly`() throws {

            let expectedURL = BaseURL(
                scheme: "https",
                host: "api.example.com",
                port: 8080
            )

            try assertRequest {
                FullyComposedRequest()
            } expected: {
                $0.url = expectedURL
                $0.method = .post
                $0.path = "v1/users/profile"
                $0.query = "sort=asc&page=2"
                $0.headers = [.accept: "application/json", .contentType: "application/json"]
                $0.timeoutInterval = .seconds(30)
                $0.cachePolicy = .reloadIgnoringLocalCacheData
            }
        }

        @Test
        func `custom modifier via chain`() throws {

            let baseURL = BaseURL(
                scheme: "https",
                host: "api.example.com"
            )

            try assertRequest {
                Endpoint()
                    .baseURL(baseURL)
                    .modifier(ApiVersionModifier(version: "v1"))
                    .path("users")
            } expected: {
                $0.url = baseURL
                $0.path = "v1/users"
                $0.headers = [.accept: "application/json"]
            }
        }
    }
}
