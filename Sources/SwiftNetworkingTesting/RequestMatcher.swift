import Foundation
import SwiftNetworking

/// A predicate that determines whether a ``PreparedRequest`` satisfies a given condition.
///
/// Combine matchers with the `&&`, `||`, and prefix `!` operators to build compound predicates.
/// Nested `.all` and `.anyOf` matchers are automatically flattened for efficiency.
///
/// ```swift
/// session.stub(
///     .method(.post) && .path("/users") && .custom { $0.bearerToken != nil },
///     .json(User(id: 1, name: "Alice"))
/// )
/// ```
///
/// - SeeAlso: ``MockNetworkSession/stub(_:_:)``
public indirect enum RequestMatcher: Sendable {

    // MARK: - Cases

    /// Matches any request.
    case any

    /// Matches requests with the specified HTTP method.
    case method(SwiftNetworking.Method)

    /// Matches requests whose URL scheme equals the given value (e.g. `"https"`, `"wss"`).
    case scheme(String)

    /// Matches requests whose URL host equals the given value (exact, case-sensitive).
    case host(String)

    /// Matches requests whose URL port equals the given value.
    case port(Int)

    /// Matches requests whose URL path exactly equals the given ``Path``.
    case path(Path)

    /// Matches requests whose URL path begins with the given components.
    case pathPrefix([String])

    /// Matches requests that carry a query parameter with the given name.
    ///
    /// When `value` is non-`nil`, the parameter's value must also match. When `value` is `nil`,
    /// presence of the parameter is sufficient.
    case query(name: String, value: String?)

    /// Matches requests that carry a header with the given key.
    ///
    /// When `value` is non-`nil`, the header's value must also match. When `value` is `nil`,
    /// presence of the header is sufficient.
    case header(key: Headers.Key, value: String?)

    /// Matches requests whose `Authorization` header equals `Bearer <token>`.
    case bearer(token: String)

    /// Matches requests whose `Authorization` header equals `Basic <base64(username:password)>`.
    case basic(username: String, password: String)

    /// Matches requests whose inline or upload body data exactly equals the given bytes.
    case body(Data)

    /// Matches requests whose identifier equals the given string.
    case id(String)

    /// Matches requests that satisfy every sub-matcher (logical AND).
    ///
    /// Prefer the `&&` operator, which automatically flattens nested `.all` trees.
    case all([RequestMatcher])

    /// Matches requests that satisfy at least one sub-matcher (logical OR).
    ///
    /// Prefer the `||` operator, which automatically flattens nested `.anyOf` trees.
    case anyOf([RequestMatcher])

    /// Matches requests that do *not* satisfy the given matcher.
    ///
    /// Prefer the prefix `!` operator.
    case not(RequestMatcher)

    /// Matches requests for which the given predicate returns `true`.
    case custom(@Sendable (PreparedRequest) -> Bool)
}

// MARK: - Matching
extension RequestMatcher {

    /// Returns whether this matcher accepts the given request.
    ///
    /// - Parameter request: The ``PreparedRequest`` to test.
    /// - Returns: `true` if the request satisfies this matcher's condition.
    public func matches(_ request: PreparedRequest) -> Bool {

        switch self {
        case .any:
            return true

        case let .method(method):
            return request.method == method

        case let .scheme(scheme):
            return request.url?.scheme == scheme

        case let .host(host):
            return request.url?.host == host

        case let .port(port):
            return request.url?.port == UInt(port)

        case let .path(path):
            return request.path?.pathComponents == path.pathComponents

        case let .pathPrefix(prefix):
            let components = request.path?.pathComponents ?? []
            return components.starts(with: prefix)

        case let .query(name, value):
            guard let item = request.query?.item(withKey: name) else {
                return false
            }
            guard let value else {
                return true
            }
            return item.values?.contains(value) ?? false

        case let .header(key, value):
            guard let header = request.headers?.values(forKey: key) else {
                return false
            }
            guard let value else {
                return true
            }
            return header.values.contains(value)

        case let .bearer(token):
            return headerValues(in: request, forKey: .authorization)
                .contains("Bearer \(token)")

        case let .basic(username, password):
            let encoded = Data("\(username):\(password)".utf8).base64EncodedString()
            return headerValues(in: request, forKey: .authorization)
                .contains("Basic \(encoded)")

        case let .body(data):
            return bodyData(of: request) == data

        case let .id(id):
            return request.id == id

        case let .all(matchers):
            return matchers.allSatisfy { $0.matches(request) }

        case let .anyOf(matchers):
            return matchers.contains { $0.matches(request) }

        case let .not(matcher):
            return !matcher.matches(request)

        case let .custom(predicate):
            return predicate(request)
        }
    }
}

// MARK: - Helpers
extension RequestMatcher {

    private func headerValues(
        in request: PreparedRequest,
        forKey key: Headers.Key
    ) -> [String] {

        request.headers?.values(forKey: key)?.values ?? []
    }

    private func bodyData(of request: PreparedRequest) -> Data? {

        switch request.body {
        case let .inline(data):
            return data
        case let .upload(.data(data)):
            return data
        case .upload(.file), .none:
            return nil
        }
    }
}
