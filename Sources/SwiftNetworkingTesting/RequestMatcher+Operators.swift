import SwiftNetworking

// MARK: - Combining operators
extension RequestMatcher {

    /// Returns a matcher that requires both operands to match (logical AND).
    ///
    /// Nested `.all` matchers are flattened into a single level automatically.
    public static func && (
        lhs: RequestMatcher,
        rhs: RequestMatcher
    ) -> RequestMatcher {

        switch (lhs, rhs) {
        case let (.all(left), .all(right)):
            .all(left + right)
        case let (.all(left), right):
            .all(left + [right])
        case let (left, .all(right)):
            .all([left] + right)
        case let (left, right):
            .all([left, right])
        }
    }

    /// Returns a matcher that requires at least one operand to match (logical OR).
    ///
    /// Nested `.anyOf` matchers are flattened into a single level automatically.
    public static func || (
        lhs: RequestMatcher,
        rhs: RequestMatcher
    ) -> RequestMatcher {

        switch (lhs, rhs) {
        case let (.anyOf(left), .anyOf(right)):
            .anyOf(left + right)
        case let (.anyOf(left), right):
            .anyOf(left + [right])
        case let (left, .anyOf(right)):
            .anyOf([left] + right)
        case let (left, right):
            .anyOf([left, right])
        }
    }

    /// Returns a matcher that passes when the operand does not match (logical NOT).
    public static prefix func ! (matcher: RequestMatcher) -> RequestMatcher {
        .not(matcher)
    }
}
