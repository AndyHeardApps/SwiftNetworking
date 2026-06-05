import Testing
@testable import SwiftNetworking

@Suite
struct FullRequest {}

// MARK: - Api version modifier
extension FullRequest {

    struct ApiVersionModifier: RequestModifier {

        // MARK: Properties
        let version: String

        // MARK: Functions
        borrowing func body(_ content: consuming RequestModifierContent) -> some Request {

            content.body
                .headers([.accept: "application/json"] as Headers)
                .path(version)
        }
    }
}

// MARK: - Fully composed request
extension FullRequest {

    struct FullyComposedRequest: Request {

        // MARK: Body
        var body: some Request {

            Endpoint()
                .baseURL(BaseURL(
                    scheme: "https",
                    host: "api.example.com",
                    port: 8080
                ))
                .method(.post)
                .path("v1/users")
                .path("profile")
                .query("sort=asc")
                .query(Query.Item.string(
                    key: "page",
                    value: "2"
                ))
                .headers([.accept: "application/json"] as Headers)
                .headers([.contentType: "application/json"] as Headers)
                .timeout(.seconds(30))
                .cachePolicy(.reloadIgnoringLocalCacheData)
        }
    }
}
