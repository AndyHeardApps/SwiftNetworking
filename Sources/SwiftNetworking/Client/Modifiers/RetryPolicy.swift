import Foundation

/// Describes how a ``Client`` retries failed requests.
///
/// Pass a `RetryPolicy` to ``Client/retry(_:clock:)`` to add automatic retry behaviour:
///
/// ```swift
/// let client = SessionClient(URLSessionNetworkSession())
///     .baseURL(#url("https://api.example.com"))
///     .retry(RetryPolicy(
///         maxRetries: 3,
///         backoff: .exponential(base: .seconds(1))
///     ))
/// ```
///
/// The default `shouldRetry` predicate retries only on network errors (`case .failure`) for
/// idempotent HTTP methods. Override it to retry on specific status codes or non-idempotent methods.
///
/// - SeeAlso: ``RetryPolicy/Backoff``, ``Client/retry(_:clock:)``
public struct RetryPolicy: Sendable {

    // MARK: - Properties

    /// The maximum number of retry attempts before giving up.
    public let maxRetries: Int

    /// The delay strategy between attempts, or `nil` to retry immediately.
    public let backoff: Backoff?

    /// Decides whether a given result warrants a retry.
    ///
    /// Receives the response result, the HTTP method, and the current attempt index (0-based).
    /// Return `true` to retry.
    public let shouldRetry: @Sendable (Result<Response<Data>, SwiftNetworkingError>, Method, Int) -> Bool

    // MARK: - Initializer

    /// Creates a retry policy.
    ///
    /// - Parameters:
    ///   - maxRetries: Maximum number of additional attempts after the first failure.
    ///   - backoff: The delay strategy between attempts. `nil` retries immediately.
    ///   - shouldRetry: Predicate that decides whether to retry. The default retries network
    ///     failures on idempotent methods only.
    public init(
        maxRetries: Int,
        backoff: Backoff? = nil,
        shouldRetry: @escaping @Sendable (Result<Response<Data>, SwiftNetworkingError>, Method, Int) -> Bool = { result, method, _ in
            guard
                case .failure = result,
                method.isIdempotent
            else {
                return false
            }

            return true
        }
    ) {

        self.maxRetries = maxRetries
        self.backoff = backoff
        self.shouldRetry = shouldRetry
    }
}

// MARK: - Backoff
extension RetryPolicy {

    /// Specifies the delay strategy between retry attempts.
    ///
    /// - SeeAlso: ``RetryPolicy``
    public struct Backoff: Sendable, Hashable {

        // MARK: Properties
        private let kind: Kind

        // MARK: Initializer
        private init(_ kind: Kind) {
            self.kind = kind
        }

        // MARK: Factories

        /// Waits a constant duration before every retry.
        ///
        /// - Parameter duration: The fixed wait between attempts.
        public static func fixed(_ duration: Duration) -> Backoff {
            Backoff(.fixed(duration))
        }

        /// Waits an exponentially increasing duration before each retry.
        ///
        /// The delay for attempt `n` is `base * multiplier^(n-1)`. Enabling `jitter` multiplies
        /// the computed delay by a random factor in `[0, 1]` to spread load across clients.
        ///
        /// ```swift
        /// .exponential(base: .seconds(1))          // 1s, 2s, 4s, 8s …
        /// .exponential(base: .seconds(1), jitter: true)  // randomised
        /// ```
        ///
        /// - Parameters:
        ///   - base: The initial delay duration.
        ///   - multiplier: The growth factor per attempt. Defaults to `2`.
        ///   - jitter: When `true`, randomises each delay to reduce thundering-herd effects.
        public static func exponential(
            base: Duration,
            multiplier: Double = 2,
            jitter: Bool = false
        ) -> Backoff {
            Backoff(.exponential(base: base, multiplier: multiplier, jitter: jitter))
        }

        // MARK: Derived
        func delay(forAttempt attempt: Int) -> Duration {

            switch kind {
            case let .fixed(duration):
                return duration
            case let .exponential(base, multiplier, jitter):
                let exponent = max(attempt - 1, 0)
                let scale = pow(multiplier, Double(exponent))
                let scaled = base * scale

                guard jitter else {
                    return scaled
                }

                return scaled * Double.random(in: 0...1)
            }
        }
    }
}

// MARK: - Backoff kind
extension RetryPolicy.Backoff {

    private enum Kind: Sendable, Hashable {

        // Cases
        case fixed(Duration)
        case exponential(base: Duration, multiplier: Double, jitter: Bool)
    }
}
