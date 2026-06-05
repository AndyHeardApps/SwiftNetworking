import Foundation
import Synchronization
import Testing
@testable import SwiftNetworking

extension `Transport layer` {

    @Suite
    struct Redirect {

        // MARK: - Helpers
        private static func httpResponse(
            url: String = "https://origin.example.com"
        ) -> HTTPURLResponse {

            HTTPURLResponse(
                url: URL(string: url)!,
                statusCode: 302,
                httpVersion: nil,
                headerFields: nil
            )!
        }

        private static func request(
            url: String,
            authorization: String? = "Bearer token"
        ) -> URLRequest {

            var request = URLRequest(url: URL(string: url)!)

            if let authorization {
                request.setValue(
                    authorization,
                    forHTTPHeaderField: "Authorization"
                )
            }

            return request
        }

        // MARK: - dontFollow
        @Test
        func `dontFollow stops the redirect`() {

            let resolved = resolveRedirect(
                policy: .dontFollow,
                response: Self.httpResponse(),
                newRequest: Self.request(url: "https://origin.example.com/next"),
                originalRequest: Self.request(url: "https://origin.example.com")
            )

            #expect(resolved == nil)
        }

        // MARK: - follow
        @Test
        func `follow keeps Authorization on a same-host redirect`() {

            let resolved = resolveRedirect(
                policy: .follow,
                response: Self.httpResponse(),
                newRequest: Self.request(url: "https://origin.example.com/next"),
                originalRequest: Self.request(url: "https://origin.example.com")
            )

            #expect(resolved?.value(forHTTPHeaderField: "Authorization") == "Bearer token")
        }

        @Test
        func `follow strips Authorization on a cross-host redirect`() {

            let resolved = resolveRedirect(
                policy: .follow,
                response: Self.httpResponse(),
                newRequest: Self.request(url: "https://other.example.com/next"),
                originalRequest: Self.request(url: "https://origin.example.com")
            )

            #expect(resolved != nil)
            #expect(resolved?.value(forHTTPHeaderField: "Authorization") == nil)
        }

        @Test
        func `nil policy defaults to follow`() {

            let resolved = resolveRedirect(
                policy: nil,
                response: Self.httpResponse(),
                newRequest: Self.request(url: "https://origin.example.com/next"),
                originalRequest: Self.request(url: "https://origin.example.com")
            )

            #expect(resolved != nil)
        }

        // MARK: - custom
        @Test
        func `custom decision can deny the redirect`() {

            let resolved = resolveRedirect(
                policy: .custom { _, _ in
                    false
                },
                response: Self.httpResponse(),
                newRequest: Self.request(url: "https://origin.example.com/next"),
                originalRequest: Self.request(url: "https://origin.example.com")
            )

            #expect(resolved == nil)
        }

        @Test
        func `custom decision can allow the redirect with the new URL`() {

            let capturedURL = Mutex<URL?>(nil)
            let resolved = resolveRedirect(
                policy: .custom { _, newURL in
                    capturedURL.withLock { $0 = newURL }
                    return true
                },
                response: Self.httpResponse(),
                newRequest: Self.request(url: "https://origin.example.com/next"),
                originalRequest: Self.request(url: "https://origin.example.com")
            )

            #expect(resolved != nil)
            #expect(capturedURL.withLock { $0 } == URL(string: "https://origin.example.com/next"))
        }
    }
}
