import Testing
@testable import SwiftNetworking

extension FullRequest {

    @Suite
    struct Unit {

        @Test
        func `custom modifier applies path and headers`() throws {

            let result = try build(
                Endpoint().modifier(ApiVersionModifier(version: "v2"))
            )

            #expect(result.path?.pathComponents == ["v2"])
            #expect(result.headers?.values(forKey: .accept) != nil)
        }

        @Test
        func `concrete request description is non-empty`() throws {

            let result = try build(
                Endpoint().baseURL(BaseURL(
                    scheme: "https",
                    host: "example.com"
                ))
            )

            #expect(!result.description.isEmpty)
            #expect(result.description.contains("https"))
        }
    }
}
