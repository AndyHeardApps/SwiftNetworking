import Foundation

struct RetryModifier: ClientModifier {

    // MARK: - Properties
    let policy: RetryPolicy
    let clock: any Clock<Duration>

    // MARK: - ClientModifier
    func intercept<Content: TransportBody>(
        _ request: PreparedRequest,
        next: ClientNext<Content>
    ) async throws(SwiftNetworkingError) -> Response<Content> {

        var attempt = 0

        while true {
            let result: Result<Response<Content>, SwiftNetworkingError>

            do {
                result = .success(try await next(request))
            } catch {
                result = .failure(error)
            }

            let mayRetry = attempt < policy.maxRetries
                && !Task.isCancelled
                && !result.isCancellation
                && policy.shouldRetry(
                    result.statusProbe(),
                    request.method,
                    attempt
                )

            if mayRetry {
                attempt += 1

                if let delay = retryDelay(for: result, attempt: attempt) {
                    do {
                        try await clock.sleep(for: delay)
                    } catch {
                        throw .cancelled
                    }
                }

                continue
            }

            switch consume result {
            case let .success(response):
                return response
            case let .failure(error):
                throw error
            }
        }
    }
}

// MARK: - Retry timing
extension RetryModifier {

    private func retryDelay<Content: TransportBody>(
        for result: Result<Response<Content>, SwiftNetworkingError>,
        attempt: Int
    ) -> Duration? {

        if
            case let .success(response) = result,
            response.statusCode == .tooManyRequests || response.statusCode == .serviceUnavailable,
            let retryAfter = Self.retryAfterDelay(from: response.headers)
        {
            return retryAfter
        }

        return policy.backoff?.delay(forAttempt: attempt)
    }

    private static func retryAfterDelay(from headers: Headers) -> Duration? {

        guard let value = headers.values(forKey: "Retry-After")?.values.first else {
            return nil
        }

        if let seconds = Int(value) {
            return .seconds(max(seconds, 0))
        }

        guard let date = httpDateFormatter.date(from: value) else {
            return nil
        }

        return .seconds(max(date.timeIntervalSinceNow, 0))
    }

    private static let httpDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "GMT")
        formatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
        return formatter
    }()
}

// MARK: - Retry probe
extension Result {

    fileprivate func statusProbe<Content>(
    ) -> Result<Response<Data>, SwiftNetworkingError>
    where Success == Response<Content>, Failure == SwiftNetworkingError {

        switch self {
        case let .success(response):
            return .success(
                Response(
                    statusCode: response.statusCode,
                    headers: response.headers,
                    content: Data()
                )
            )
        case let .failure(error):
            return .failure(error)
        }
    }
}

// MARK: - Cancellation
extension Result where Failure == SwiftNetworkingError {

    fileprivate var isCancellation: Bool {

        guard case let .failure(error) = self else {
            return false
        }

        return error.isCancellation
    }
}

// MARK: - DSL
extension Client {

    /// Adds automatic retry behaviour to this client.
    ///
    /// Failed requests are retried according to the policy's `maxRetries`, `backoff`, and
    /// `shouldRetry` predicate. The `Retry-After` header is honoured for `429` and `503`
    /// responses, overriding the backoff delay. Cancelled tasks are never retried.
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
    /// - Parameters:
    ///   - policy: Defines when and how often to retry.
    ///   - clock: The clock used for backoff delays. Defaults to `ContinuousClock`.
    /// - Returns: A client that retries according to `policy`.
    ///
    /// - SeeAlso: ``RetryPolicy``
    public func retry(
        _ policy: RetryPolicy,
        clock: any Clock<Duration> = ContinuousClock()
    ) -> some Client {
        modifier(
            RetryModifier(
                policy: policy,
                clock: clock
            )
        )
    }
}
