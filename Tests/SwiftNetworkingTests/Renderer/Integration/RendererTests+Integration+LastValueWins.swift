import Testing
@testable import SwiftNetworking

extension RequestRendering.Integration {

    @Suite
    struct `Last value wins` {

        @Test
        func `base url`() throws {

            let first = BaseURL(
                scheme: "https",
                host: "first.com"
            )
            let second = BaseURL(
                scheme: "https",
                host: "second.com"
            )

            try assertRequest {
                Endpoint().baseURL(first).baseURL(second)
            } expected: {
                $0.url = second
            }
        }

        @Test
        func method() throws {

            try assertRequest {
                Endpoint().method(.get).method(.post)
            } expected: {
                $0.method = .post
            }
        }

        @Test
        func timeout() throws {

            try assertRequest {
                Endpoint().timeout(.seconds(10)).timeout(.seconds(30))
            } expected: {
                $0.timeoutInterval = .seconds(30)
            }
        }

        @Test
        func `cache policy`() throws {

            try assertRequest {
                Endpoint()
                    .cachePolicy(.useProtocolCachePolicy)
                    .cachePolicy(.reloadIgnoringLocalCacheData)
            } expected: {
                $0.cachePolicy = .reloadIgnoringLocalCacheData
            }
        }
    }
}
