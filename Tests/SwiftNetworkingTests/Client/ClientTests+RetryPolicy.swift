import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct `Retry policy` {

        @Test
        func `default shouldRetry retries an idempotent failure`() {

            let policy = RetryPolicy(maxRetries: 3)
            let error = SwiftNetworkingError.transport(URLError(.timedOut))

            #expect(policy.shouldRetry(.failure(error), .get, 0) == true)
        }

        @Test
        func `default shouldRetry does not retry a non-idempotent failure`() {

            let policy = RetryPolicy(maxRetries: 3)
            let error = SwiftNetworkingError.transport(URLError(.timedOut))

            #expect(policy.shouldRetry(.failure(error), .post, 0) == false)
        }

        @Test
        func `default shouldRetry returns false on success`() {

            let policy = RetryPolicy(maxRetries: 3)
            let success = Response<Data>(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )

            #expect(policy.shouldRetry(.success(success), .get, 0) == false)
        }

        @Test
        func `custom shouldRetry predicate is used`() {

            let policy = RetryPolicy(maxRetries: 3) { result, _, _ in
                if case .failure = result { return false }
                return true
            }

            let error = SwiftNetworkingError.transport(URLError(.timedOut))
            let success = Response<Data>(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )

            #expect(policy.shouldRetry(.failure(error), .get, 0) == false)
            #expect(policy.shouldRetry(.success(success), .get, 0) == true)
        }

        @Test
        func `maxRetries is respected`() {

            let policy = RetryPolicy(maxRetries: 5)

            #expect(policy.maxRetries == 5)
        }

        @Test
        func `backoff is stored`() {

            let policy = RetryPolicy(
                maxRetries: 1,
                backoff: .fixed(.seconds(2))
            )

            #expect(policy.backoff == .fixed(.seconds(2)))
        }

        // MARK: - Backoff
        @Test
        func `fixed backoff returns the same delay for every attempt`() {

            let backoff = RetryPolicy.Backoff.fixed(.seconds(3))

            #expect(backoff.delay(forAttempt: 1) == .seconds(3))
            #expect(backoff.delay(forAttempt: 5) == .seconds(3))
        }

        @Test
        func `exponential backoff grows per attempt`() {

            let backoff = RetryPolicy.Backoff.exponential(base: .seconds(1), multiplier: 2)

            #expect(backoff.delay(forAttempt: 1) == .seconds(1))
            #expect(backoff.delay(forAttempt: 2) == .seconds(2))
            #expect(backoff.delay(forAttempt: 3) == .seconds(4))
        }
    }
}
