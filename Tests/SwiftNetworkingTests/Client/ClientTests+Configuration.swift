import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Configuration {

        // MARK: - Base URL
        @Test
        func `baseURL applies to a request with no URL`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let client = SessionClient(session)
                .baseURL(BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ))

            let _ = try await client.send(Endpoint())

            let request = try #require(session.capturedRequests.first)
            #expect(request.url == BaseURL(scheme: "https", host: "api.example.com"))
        }

        @Test
        func `a request that sets its own URL overrides the client baseURL`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let client = SessionClient(session)
                .baseURL(BaseURL(
                    scheme: "https",
                    host: "api.example.com"
                ))

            let _ = try await client.send(Endpoint(BaseURL(
                scheme: "https",
                host: "other.example.com"
            )))

            let request = try #require(session.capturedRequests.first)
            #expect(request.url == BaseURL(scheme: "https", host: "other.example.com"))
        }

        // MARK: - Headers (additive merge)
        @Test
        func `defaultHeaders are present even when the request adds its own headers`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let client = SessionClient(session)
                .defaultHeaders(["X-API-Key": "secret"])

            let _ = try await client.send(Endpoint().headers(["X-Trace": "abc"]))

            let request = try #require(session.capturedRequests.first)
            let headers = try #require(request.headers)
            #expect(headers.values(forKey: "X-API-Key")?.values == ["secret"])
            #expect(headers.values(forKey: "X-Trace")?.values == ["abc"])
        }

        @Test
        func `a header key set on both client and request keeps both values`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let client = SessionClient(session)
                .defaultHeaders(["X-Custom": "client"])

            let _ = try await client.send(Endpoint().headers(["X-Custom": "request"]))

            let request = try #require(session.capturedRequests.first)
            let values = try #require(request.headers?.values(forKey: "X-Custom")?.values)
            #expect(values == ["client", "request"])
        }

        // MARK: - Query (additive merge)
        @Test
        func `defaultQuery is merged with per-request query`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let client = SessionClient(session)
                .defaultQuery(["api_key": "secret"])

            let _ = try await client.send(Endpoint().query(["page": "1"]))

            let request = try #require(session.capturedRequests.first)
            let query = try #require(request.query)
            #expect(query.item(withKey: "api_key")?.values == ["secret"])
            #expect(query.item(withKey: "page")?.values == ["1"])
        }

        // MARK: - Scalar fallbacks
        @Test
        func `timeout applies as a fallback and is overridden per-request`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            session.enqueue(okResponse())
            let client = SessionClient(session).timeout(.seconds(30))

            let _ = try await client.send(Endpoint())
            let fallback = try #require(session.capturedRequests.first)
            #expect(fallback.timeoutInterval == .seconds(30))

            let _ = try await client.send(Endpoint().timeout(.seconds(5)))
            let overridden = try #require(session.capturedRequests.last)
            #expect(overridden.timeoutInterval == .seconds(5))
        }

        @Test
        func `cachePolicy applies as a fallback and is overridden per-request`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            session.enqueue(okResponse())
            let client = SessionClient(session).cachePolicy(.returnCacheDataElseLoad)

            let _ = try await client.send(Endpoint())
            let fallback = try #require(session.capturedRequests.first)
            #expect(fallback.cachePolicy == .returnCacheDataElseLoad)

            let _ = try await client.send(Endpoint().cachePolicy(.reloadIgnoringLocalCacheData))
            let overridden = try #require(session.capturedRequests.last)
            #expect(overridden.cachePolicy == .reloadIgnoringLocalCacheData)
        }

        // MARK: - Composition order
        @Test
        func `baseURL applies regardless of compose order with retry`() async throws {

            let expected = BaseURL(
                scheme: "https",
                host: "api.example.com"
            )

            let outerSession = MockNetworkSession()
            outerSession.enqueue(okResponse())
            let configThenRetry = SessionClient(outerSession)
                .baseURL(expected)
                .retry(RetryPolicy(maxRetries: 0))

            let _ = try await configThenRetry.send(Endpoint())

            #expect(outerSession.capturedRequests.first?.url == expected)

            let innerSession = MockNetworkSession()
            innerSession.enqueue(okResponse())
            let retryThenConfig = SessionClient(innerSession)
                .retry(RetryPolicy(maxRetries: 0))
                .baseURL(expected)

            let _ = try await retryThenConfig.send(Endpoint())

            #expect(innerSession.capturedRequests.first?.url == expected)
        }
    }
}
