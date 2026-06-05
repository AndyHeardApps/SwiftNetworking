import Foundation
import Testing
@testable import SwiftNetworking

extension `Transport layer` {

    @Suite
    struct `URL request assembly` {

        @Test
        func `fails with invalidRequest when no baseURL`() {

            let request = PreparedRequest()

            let result = URLSessionNetworkSession.makeURLRequest(from: request)

            guard case .failure(.invalidRequest) = result else {
                Issue.record("expected an invalidRequest failure")
                return
            }
        }

        @Test
        func `assembles scheme and host`() throws {

            let request = PreparedRequest(url: BaseURL(
                scheme: "https",
                host: "api.example.com"
            ))
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.url?.scheme == "https")
            #expect(urlRequest.url?.host() == "api.example.com")
        }

        @Test
        func `includes port when set`() throws {

            let request = PreparedRequest(url: BaseURL(
                scheme: "http",
                host: "localhost",
                port: 8080
            ))
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.url?.port == 8080)
        }

        @Test
        func `appends request path to baseURL path`() throws {

            let request = PreparedRequest(
                url: BaseURL(
                    scheme: "https",
                    host: "api.example.com",
                    path: "v1"
                ),
                path: "users"
            )
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.url?.path() == "/v1/users")
        }

        @Test
        func `encodes query items`() throws {

            let request = PreparedRequest(
                url: BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ),
                query: ["search": "swift"]
            )
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()
            let items = URLComponents(
                url: try #require(urlRequest.url),
                resolvingAgainstBaseURL: false
            )?
                .queryItems

            #expect(items?.contains(URLQueryItem(name: "search", value: "swift")) == true)
        }

        @Test
        func `sets http method`() throws {

            let request = PreparedRequest(
                url: BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ),
                method: .post
            )
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.httpMethod == "POST")
        }

        @Test
        func `sets request headers`() throws {

            let request = PreparedRequest(
                url: BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ),
                headers: [.contentType: ContentType.json]
            )
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.value(forHTTPHeaderField: "Content-Type") == "application/json")
        }

        @Test
        func `sets http body`() throws {

            let body = Data("payload".utf8)
            let request = PreparedRequest(
                url: BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ),
                method: .post,
                body: .inline(body)
            )
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.httpBody == body)
        }

        @Test
        func `drops the body on a GET request`() throws {

            let request = PreparedRequest(
                url: BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ),
                method: .get,
                body: .inline(Data("payload".utf8))
            )
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.httpBody == nil)
        }

        @Test
        func `sets timeout interval`() throws {

            let request = PreparedRequest(
                url: BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ),
                timeoutInterval: .seconds(30)
            )
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.timeoutInterval == 30)
        }

        @Test
        func `maps cache policy`() throws {

            let request = PreparedRequest(
                url: BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ),
                cachePolicy: .reloadIgnoringLocalCacheData
            )
            let urlRequest = try URLSessionNetworkSession.makeURLRequest(from: request).get()

            #expect(urlRequest.cachePolicy == .reloadIgnoringLocalCacheData)
        }
    }
}
