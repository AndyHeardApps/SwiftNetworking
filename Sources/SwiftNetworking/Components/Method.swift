
/// An HTTP request method.
///
/// Use `Method` wherever a request's HTTP verb is required — both in the request DSL
/// and when authoring ``RetryPolicy`` rules that distinguish idempotent from non-idempotent
/// operations.
///
/// ```swift
/// Endpoint()
///     .method(.post)
///     .body(payload)
/// ```
///
/// - SeeAlso: ``Request/method(_:)``
public enum Method: Hashable, CaseIterable, Sendable {

    // MARK: - Cases

    /// Retrieves a resource without side effects.
    case get

    /// Replaces a resource entirely with the supplied representation.
    case put

    /// Submits data to be processed, creating or updating a resource.
    case post

    /// Removes a resource.
    case delete

    /// Applies a partial update to a resource.
    case patch

    /// Retrieves the response headers only, without the body.
    case head

    /// Describes the communication options available for a resource.
    case options

    /// Performs a message loop-back test along the request path.
    case trace

    /// Establishes a tunnel to a server, typically for TLS through an HTTP proxy.
    case connect
}

// MARK: - Derived
extension Method {

    /// Whether the method is idempotent.
    ///
    /// Idempotent methods produce the same server state regardless of how many times they
    /// are applied. ``RetryPolicy`` uses this flag to decide whether a failed request is safe
    /// to retry automatically.
    ///
    /// The following methods are idempotent: ``get``, ``head``, ``put``, ``delete``,
    /// ``options``, and ``trace``. ``post``, ``patch``, and ``connect`` are not.
    public var isIdempotent: Bool {

        switch self {
        case .get, .head, .put, .delete, .options, .trace:
            true
        case .post, .patch, .connect:
            false
        }
    }
}

// MARK: - Custom string convertible
extension Method: CustomStringConvertible {

    /// The uppercase HTTP method token, as defined by RFC 9110.
    public var description: String {

        switch self {
        case .get:
            "GET"
        case .put:
            "PUT"
        case .post:
            "POST"
        case .delete:
            "DELETE"
        case .patch:
            "PATCH"
        case .head:
            "HEAD"
        case .options:
            "OPTIONS"
        case .trace:
            "TRACE"
        case .connect:
            "CONNECT"
        }
    }
}
