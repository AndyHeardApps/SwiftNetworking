import Testing
@testable import SwiftNetworking

extension RequestRendering {

    @Suite
    struct Integration {

        @Test
        func `empty endpoint has all defaults`() throws {

            try assertRequest {
                Endpoint()
            }
        }

        @Test
        func `endpoint description`() {
            #expect(Endpoint().description.contains("Endpoint"))
        }

        @Test
        func `base url modifier`() throws {

            let baseURL = BaseURL(
                scheme: "https",
                host: "example.com"
            )

            try assertRequest {
                Endpoint().baseURL(baseURL)
            } expected: {
                $0.url = baseURL
            }
        }

        @Test(arguments: Method.allCases)
        func `method modifier`(_ method: Method) throws {

            try assertRequest {
                Endpoint().method(method)
            } expected: {
                $0.method = method
            }
        }

        @Test
        func `path modifier`() throws {

            try assertRequest {
                Endpoint().path("users/profile")
            } expected: {
                $0.path = "users/profile"
            }
        }

        @Test
        func `query modifier`() throws {

            try assertRequest {
                Endpoint().query(Query.Item.string(
                    key: "page",
                    value: "1"
                ))
            } expected: {
                $0.query = "page=1"
            }
        }

        @Test
        func `headers modifier`() throws {

            try assertRequest {
                Endpoint().headers([.accept: "application/json"] as Headers)
            } expected: {
                $0.headers = [.accept: "application/json"]
            }
        }

        @Test
        func `timeout modifier`() throws {

            try assertRequest {
                Endpoint().timeout(.seconds(30))
            } expected: {
                $0.timeoutInterval = .seconds(30)
            }
        }

        @Test
        func `cache policy modifier`() throws {

            try assertRequest {
                Endpoint().cachePolicy(.reloadIgnoringLocalCacheData)
            } expected: {
                $0.cachePolicy = .reloadIgnoringLocalCacheData
            }
        }

        @Test
        func `redirects dontFollow modifier`() throws {

            let node = Renderer().render(
                Endpoint().redirects(.dontFollow),
                configuration: .init()
            )
            let result = try Renderer().buildRequest(from: node)

            #expect(result.redirectPolicy?.description == "dontFollow")
        }

        @Test
        func `redirects follow modifier`() throws {

            let node = Renderer().render(
                Endpoint().redirects(.follow),
                configuration: .init()
            )
            let result = try Renderer().buildRequest(from: node)

            #expect(result.redirectPolicy?.description == "follow")
        }

        @Test
        func `redirects custom modifier`() throws {

            let node = Renderer().render(
                Endpoint().redirects(.custom { _, _ in true }),
                configuration: .init()
            )
            let result = try Renderer().buildRequest(from: node)

            #expect(result.redirectPolicy?.description == "custom")
        }

        @Test
        func `resource timeout modifier`() throws {

            let node = Renderer().render(
                Endpoint().resourceTimeout(.seconds(120)),
                configuration: .init()
            )
            let result = try Renderer().buildRequest(from: node)

            #expect(result.resourceTimeout == .seconds(120))
        }
    }
}
