import Foundation
import Synchronization
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Logging {

        // MARK: - Helpers
        private static func capturing() -> (sink: @Sendable (String) -> Void, lines: () -> [String]) {

            let captured = Mutex<[String]>([])
            let sink: @Sendable (String) -> Void = { line in
                captured.withLock { $0.append(line) }
            }

            return (sink, { captured.withLock { $0 } })
        }

        // MARK: - Detail selection
        @Test
        func `requestLine logs only the outgoing request`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .requestLine,
                to: sink
            )

            let _ = try await client.send(Endpoint())

            let logged = lines()
            #expect(logged.count == 1)
            #expect(logged[0].hasPrefix("→"))
        }

        @Test
        func `responseStatus logs the status code`() async throws {

            let session = MockNetworkSession()
            session.enqueue(response(statusCode: .notFound))
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .responseStatus,
                to: sink
            )

            let _ = try await client.send(Endpoint())

            let logged = lines()
            #expect(logged.count == 1)
            #expect(logged[0].contains("404"))
        }

        @Test
        func `responseBody is decoded as text`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse(body: Data("hello".utf8)))
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .responseBody,
                to: sink
            )

            let _ = try await client.send(Endpoint())

            #expect(lines().contains { $0.contains("hello") })
        }

        @Test
        func `empty detail set logs nothing`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse(body: Data("ignored".utf8)))
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                [],
                to: sink
            )

            let _ = try await client.send(Endpoint())

            #expect(lines().isEmpty)
        }

        @Test
        func `all logs both request and response`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse(body: Data("hi".utf8)))
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .all,
                to: sink
            )

            let _ = try await client.send(Endpoint())

            #expect(lines().count == 2)
        }

        // MARK: - Error path
        @Test
        func `errors flag logs the thrown error and rethrows`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .errors,
                to: sink
            )

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint())
            }

            let logged = lines()
            #expect(logged.count == 1)
            #expect(logged[0].hasPrefix("error:"))
        }

        @Test
        func `error is rethrown even when errors flag is off`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .responseStatus,
                to: sink
            )

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint())
            }

            #expect(lines().isEmpty)
        }

        // MARK: - Redaction
        @Test
        func `default redaction hides Authorization and Set-Cookie values`() async throws {

            let session = MockNetworkSession()
            session.enqueue(
                Response(
                    statusCode: .ok,
                    headers: ["Set-Cookie": "session=secret-cookie"],
                    content: Data()
                )
            )
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .all,
                to: sink
            )

            let _ = try await client.send(
                Endpoint().headers(["Authorization": "Bearer secret-token"])
            )

            let logged = lines().joined(separator: "\n")
            #expect(logged.contains("<redacted>"))
            #expect(!logged.contains("secret-token"))
            #expect(!logged.contains("secret-cookie"))
        }

        @Test
        func `redacting extends the default set`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .all,
                redacting: ["X-Api-Key"],
                to: sink
            )

            let _ = try await client.send(
                Endpoint().headers(["X-Api-Key": "secret-key"])
            )

            let logged = lines().joined(separator: "\n")
            #expect(logged.contains("<redacted>"))
            #expect(!logged.contains("secret-key"))
        }

        // MARK: - Request id
        @Test
        func `a request id prefixes every logged line`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .all,
                to: sink
            )

            let _ = try await client.send(Endpoint().id("fetch-user"))

            let logged = lines()
            #expect(logged.allSatisfy { $0.hasPrefix("[fetch-user] ") })
            #expect(logged.contains { $0.contains("→") })
            #expect(logged.contains { $0.contains("←") })
        }

        @Test
        func `an absent id leaves log lines unprefixed`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let (sink, lines) = Self.capturing()
            let client = SessionClient(session).logging(
                .all,
                to: sink
            )

            let _ = try await client.send(Endpoint())

            #expect(lines().allSatisfy { !$0.hasPrefix("[") })
        }
    }
}
