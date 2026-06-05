import Foundation
import Synchronization
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Retry {

        @Test
        func `success on first attempt does not retry`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let policy = RetryPolicy(maxRetries: 3)
            let client = SessionClient(session).retry(policy)

            let _ = try await client.send(Endpoint())

            #expect(session.capturedRequests.count == 1)
        }

        @Test
        func `failure retries up to maxRetries times then succeeds`() async throws {

            let session = MockNetworkSession()
            let error = SwiftNetworkingError.transport(URLError(.timedOut))
            session.enqueue(error)
            session.enqueue(error)
            session.enqueue(okResponse())
            let policy = RetryPolicy(maxRetries: 3)
            let client = SessionClient(session).retry(policy)

            let response = try await client.send(Endpoint())

            #expect(response.statusCode == .ok)
            #expect(session.capturedRequests.count == 3)
        }

        @Test
        func `failure exceeding maxRetries throws`() async throws {

            let session = MockNetworkSession()
            let error = SwiftNetworkingError.transport(URLError(.timedOut))
            session.enqueue(error)
            session.enqueue(error)
            session.enqueue(error)
            let policy = RetryPolicy(maxRetries: 2)
            let client = SessionClient(session).retry(policy)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint())
            }

            #expect(session.capturedRequests.count == 3)
        }

        @Test
        func `shouldRetry false skips retry immediately`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))
            let policy = RetryPolicy(
                maxRetries: 3,
                shouldRetry: { _, _, _ in
                    false
                }
            )
            let client = SessionClient(session).retry(policy)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint())
            }

            #expect(session.capturedRequests.count == 1)
        }

        @Test
        func `shouldRetry on status code retries then succeeds`() async throws {

            let session = MockNetworkSession()
            session.enqueue(response(statusCode: .serviceUnavailable))
            session.enqueue(okResponse())
            let policy = RetryPolicy(maxRetries: 2) { result, _, _ in
                if case let .success(response) = result {
                    return response.statusCode == .serviceUnavailable
                }

                return false
            }

            let client = SessionClient(session).retry(policy)

            let response = try await client.send(Endpoint())

            #expect(response.statusCode == .ok)
            #expect(session.capturedRequests.count == 2)
        }

        @Test
        func `backoff delay is respected`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))
            session.enqueue(okResponse())
            let policy = RetryPolicy(
                maxRetries: 1,
                backoff: .fixed(.nanoseconds(1))
            )
            let client = SessionClient(session).retry(
                policy,
                clock: ContinuousClock()
            )

            let response = try await client.send(Endpoint())

            #expect(response.statusCode == .ok)
        }

        // MARK: - Cancellation
        @Test
        func `a cancellation failure is not retried`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.cancelled)))
            session.enqueue(okResponse())
            let policy = RetryPolicy(maxRetries: 3)
            let client = SessionClient(session).retry(policy)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint())
            }
            #expect(session.capturedRequests.count == 1)
        }

        // MARK: - Idempotency
        @Test
        func `a GET failure is retried by default`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))
            session.enqueue(okResponse())
            let policy = RetryPolicy(maxRetries: 2)
            let client = SessionClient(session).retry(policy)

            let response = try await client.send(Endpoint().method(.get))

            #expect(response.statusCode == .ok)
            #expect(session.capturedRequests.count == 2)
        }

        @Test
        func `a POST failure is not retried by default`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))
            let policy = RetryPolicy(maxRetries: 2)
            let client = SessionClient(session).retry(policy)

            await #expect(throws: SwiftNetworkingError.self) {
                try await client.send(Endpoint().method(.post))
            }
            #expect(session.capturedRequests.count == 1)
        }

        @Test
        func `a custom predicate can retry a POST`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))
            session.enqueue(okResponse())
            let policy = RetryPolicy(maxRetries: 2) { result, _, _ in
                if case .failure = result { return true }
                return false
            }

            let client = SessionClient(session).retry(policy)

            let response = try await client.send(Endpoint().method(.post))

            #expect(response.statusCode == .ok)
            #expect(session.capturedRequests.count == 2)
        }

        // MARK: - Retry-After
        @Test
        func `Retry-After header drives the wait on a retried 503`() async throws {

            let session = MockNetworkSession()
            session.enqueue(
                Response(
                    statusCode: .serviceUnavailable,
                    headers: ["Retry-After": "2"],
                    content: Data()
                )
            )
            session.enqueue(okResponse())
            let clock = RecordingClock()
            let policy = RetryPolicy(
                maxRetries: 2,
                backoff: .fixed(.seconds(60))
            ) { result, _, _ in
                if case let .success(response) = result {
                    return response.statusCode == .serviceUnavailable
                }

                return false
            }

            let client = SessionClient(session).retry(
                policy,
                clock: clock
            )

            let response = try await client.send(Endpoint())

            #expect(response.statusCode == .ok)
            #expect(clock.slept.count == 1)
            let slept = try #require(clock.slept.first)
            #expect(slept > .seconds(1) && slept <= .seconds(2))
        }
    }
}

// MARK: - Recording clock
extension `Client layer`.Retry {

    private final class RecordingClock: Clock, @unchecked Sendable {

        // MARK: Associated types
        typealias Duration = Swift.Duration
        typealias Instant = ContinuousClock.Instant

        // MARK: Properties
        private let base = ContinuousClock()
        private let recorded = Mutex<[Duration]>([])

        var slept: [Duration] {
            recorded.withLock { $0 }
        }

        var now: Instant {
            base.now
        }

        var minimumResolution: Duration {
            base.minimumResolution
        }

        // MARK: Functions
        func sleep(
            until deadline: Instant,
            tolerance: Duration?
        ) async throws {
            recorded.withLock { $0.append(base.now.duration(to: deadline)) }
        }
    }
}
