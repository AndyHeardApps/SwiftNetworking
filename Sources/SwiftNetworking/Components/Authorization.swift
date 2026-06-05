import Foundation

/// An HTTP `Authorization` header value.
///
/// Use ``Headers/authorization(_:)-72wm2`` to attach an `Authorization` value to
/// a set of headers. For token-based auth that needs to refresh, reach for
/// ``OAuthAuthenticationProvider`` instead.
///
/// ```swift
/// Endpoint()
///     .headers {
///         Headers()
///             .authorization(.bearer(token: accessToken))
///     }
/// ```
///
/// - Note: The `CustomStringConvertible` conformance redacts the credential value to prevent
///   accidental logging.
///
/// - SeeAlso: ``Headers/authorization(_:)-72wm2``, ``OAuthAuthenticationProvider``
public enum Authorization: Hashable {

    // MARK: - Cases

    /// A Bearer token, sent as `Authorization: Bearer <token>`.
    case bearer(token: String)

    /// HTTP Basic credentials, Base64-encoded as `Authorization: Basic <credentials>`.
    case basic(username: String, password: String)

    /// A fully custom header value, sent verbatim.
    case custom(String)

    var headerValue: String {

        switch self {
        case let .bearer(token):
            return "Bearer \(token)"
        case let .basic(username, password):
            let credentials = Data("\(username):\(password)".utf8)
                .base64EncodedString()
            return "Basic \(credentials)"
        case let .custom(custom):
            return custom
        }
    }
}

// MARK: - Custom string convertible
extension Authorization: CustomStringConvertible {

    /// A redacted description suitable for logging.
    ///
    /// Credential values are replaced with `<redacted>` to prevent accidental exposure in logs.
    public var description: String {

        switch self {
        case .bearer:
            "Bearer <redacted>"
        case let .basic(username, _):
            "Username: \(username)\nPassword: <redacted>"
        case .custom:
            "Custom: <redacted>"
        }
    }
}
