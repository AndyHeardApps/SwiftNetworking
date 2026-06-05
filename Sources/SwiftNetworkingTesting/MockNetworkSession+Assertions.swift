import SwiftNetworking
import Testing

// MARK: - Assertions
extension MockNetworkSession {

    /// Asserts that at least one recorded request satisfies the given matcher.
    ///
    /// Records a swift-testing `Issue` at the call site if no matching request was made.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` to check against all recorded requests.
    ///   - sourceLocation: The source location passed to `Issue.record`. Defaults to the call site.
    public func expectRequest(
        _ matcher: RequestMatcher,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {

        let matches = requests(matching: matcher)
        if matches.isEmpty {
            Issue.record(
                "Expected a request matching the given matcher, but none was recorded.",
                sourceLocation: sourceLocation
            )
        }
    }

    /// Asserts that at least one recorded request satisfies the given matcher, then passes the
    /// first matching request to `body` for further inspection.
    ///
    /// Records a swift-testing `Issue` at the call site if no matching request was made, and
    /// skips calling `body` in that case.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` to check against all recorded requests.
    ///   - sourceLocation: The source location passed to `Issue.record`. Defaults to the call site.
    ///   - body: A closure that receives the first matching ``PreparedRequest`` for inspection.
    public func expectRequest(
        _ matcher: RequestMatcher,
        sourceLocation: SourceLocation = #_sourceLocation,
        _ body: (PreparedRequest) -> Void
    ) {

        guard let request = requests(matching: matcher).first else {
            Issue.record(
                "Expected a request matching the given matcher, but none was recorded.",
                sourceLocation: sourceLocation
            )
            return
        }
        body(request)
    }

    /// Asserts that exactly `count` recorded requests satisfy the given matcher.
    ///
    /// Records a swift-testing `Issue` at the call site if the count does not match.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` to check against all recorded requests.
    ///   - count: The exact number of matching requests expected.
    ///   - sourceLocation: The source location passed to `Issue.record`. Defaults to the call site.
    public func expectRequestCount(
        _ matcher: RequestMatcher,
        _ count: Int,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {

        let actual = requests(matching: matcher).count
        if actual != count {
            Issue.record(
                "Expected \(count) request(s) matching the given matcher, but found \(actual).",
                sourceLocation: sourceLocation
            )
        }
    }

    /// Asserts that no recorded request satisfies the given matcher.
    ///
    /// Records a swift-testing `Issue` at the call site if any matching request was made.
    ///
    /// - Parameters:
    ///   - matcher: The ``RequestMatcher`` to check against all recorded requests.
    ///   - sourceLocation: The source location passed to `Issue.record`. Defaults to the call site.
    public func expectNoRequest(
        _ matcher: RequestMatcher,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {

        let actual = requests(matching: matcher).count
        if actual != 0 {
            Issue.record(
                "Expected no request matching the given matcher, but found \(actual).",
                sourceLocation: sourceLocation
            )
        }
    }
}
