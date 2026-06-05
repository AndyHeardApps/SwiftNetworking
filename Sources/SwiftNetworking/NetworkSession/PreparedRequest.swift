import Foundation

/// A fully rendered HTTP request ready to be handed to a ``NetworkSession``.
///
/// `PreparedRequest` is the serialised form of a ``Request`` chain after all modifiers have
/// been applied by the renderer. It is what ``ClientModifier`` implementations receive in
/// ``ClientModifier/intercept(_:next:)`` and what ``AuthenticationProvider`` implementations
/// sign in ``AuthenticationProvider/authenticate(_:)``.
///
/// - SeeAlso: ``NetworkSession``, ``ClientModifier``, ``AuthenticationProvider``
public struct PreparedRequest: Sendable {

    // MARK: - Properties

    /// The base URL for the request.
    public var url: BaseURL?

    /// The HTTP method.
    public var method: Method

    /// The request headers, or `nil` if none were set.
    public var headers: Headers?

    /// The URL path appended to ``url``, or `nil` if none was set.
    public var path: Path?

    /// The URL query parameters, or `nil` if none were set.
    public var query: Query?

    /// The request timeout, or `nil` to use the session default.
    public var timeoutInterval: Duration?

    /// The maximum total transfer duration, or `nil` to use the session default.
    public var resourceTimeout: Duration?

    /// The request body, or `nil` for requests without a body.
    public var body: RequestBody?

    /// The cache policy, or `nil` to use the session default.
    public var cachePolicy: CachePolicy?

    /// The redirect policy, or `nil` to follow all redirects.
    public var redirectPolicy: RedirectPolicy?

    /// An optional identifier used in logging and tracing.
    public var id: String?

    // MARK: - Initializer
    public init(
        url: BaseURL? = nil,
        method: Method = .get,
        headers: Headers? = nil,
        path: Path? = nil,
        query: Query? = nil,
        timeoutInterval: Duration? = nil,
        resourceTimeout: Duration? = nil,
        body: RequestBody? = nil,
        cachePolicy: CachePolicy? = nil,
        redirectPolicy: RedirectPolicy? = nil,
        id: String? = nil
    ) {

        self.url = url
        self.method = method
        self.headers = headers
        self.path = path
        self.query = query
        self.timeoutInterval = timeoutInterval
        self.resourceTimeout = resourceTimeout
        self.body = body
        self.cachePolicy = cachePolicy
        self.redirectPolicy = redirectPolicy
        self.id = id
    }

    init(_ concreteRequest: consuming ConcreteRequest) {

        self.url = concreteRequest.url
        self.method = concreteRequest.method
        self.headers = concreteRequest.headers
        self.path = concreteRequest.path
        self.query = concreteRequest.query
        self.timeoutInterval = concreteRequest.timeoutInterval
        self.resourceTimeout = concreteRequest.resourceTimeout
        self.body = concreteRequest.body
        self.cachePolicy = concreteRequest.cachePolicy
        self.redirectPolicy = concreteRequest.redirectPolicy
        self.id = concreteRequest.id
    }
}

// MARK: - Custom string convertible
extension PreparedRequest: CustomStringConvertible {

    public var description: String {

        """
        PreparedRequest {
            url: \(url?.description.newlined().inset(by: 1), default: "nil")
            method: \(method.description.newlined().inset(by: 1))
            headers: \(headers?.description.newlined().inset(by: 1), default: "nil")
            path: \(path?.description.newlined().inset(by: 1), default: "nil")
            query: \(query?.description.newlined().inset(by: 1), default: "nil")
            timeoutInterval: \(timeoutInterval?.description.newlined().inset(by: 1), default: "nil")
            resourceTimeout: \(resourceTimeout?.description.newlined().inset(by: 1), default: "nil")
            body: \(body?.description.newlined().inset(by: 1), default: "nil")
            cachePolicy: \(cachePolicy?.description.newlined().inset(by: 1), default: "nil")
            redirectPolicy: \(redirectPolicy?.description.newlined().inset(by: 1), default: "nil")
            id: \(id, default: "nil")
        }
        """
    }
}
