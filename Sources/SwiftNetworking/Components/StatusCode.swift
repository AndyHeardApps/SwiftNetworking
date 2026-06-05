
/// An HTTP response status code.
///
/// `StatusCode` covers the full range of registered codes plus several
/// non-standard codes used by common servers. It also conforms to `Error` so
/// you can throw it directly from response-handling code when a non-success
/// status should propagate as an error.
///
/// Use the range-check properties to branch on categories rather than
/// individual codes:
///
/// ```swift
/// let response = try await client.send(request)
/// guard response.statusCode.isSuccess else {
///     throw response.statusCode
/// }
/// ```
///
/// - SeeAlso: ``Response``
public enum StatusCode: Int, CaseIterable, Error, Hashable {

    /// A status code not covered by any known case.
    case unknown = -1

    //
    // Informational - 1xx
    //

    /// `100 Continue` — the server has received the request headers and the client should proceed.
    case `continue` = 100
    /// `101 Switching Protocols` — the server is switching to the protocol requested in the `Upgrade` header.
    case switchingProtocols = 101
    /// `102 Processing` — the server has received and is processing the request, but no response is available yet.
    case processing = 102

    //
    // Success - 2xx
    //

    /// `200 OK` — the request succeeded.
    case ok = 200
    /// `201 Created` — the request succeeded and a new resource was created.
    case created = 201
    /// `202 Accepted` — the request has been received but not yet acted upon.
    case accepted = 202
    /// `203 Non-Authoritative Information` — the response metadata comes from a local or third-party copy.
    case nonAuthoritativeInformation = 203
    /// `204 No Content` — the request succeeded and there is no content to return.
    case noContent = 204
    /// `205 Reset Content` — the request succeeded; the client should reset the document view.
    case resetContent = 205
    /// `206 Partial Content` — the server delivers only part of the resource due to a range header.
    case partialContent = 206
    /// `207 Multi-Status` — the response body contains multiple independent status codes.
    case multiStatus = 207
    /// `208 Already Reported` — members of a DAV binding have already been enumerated.
    case alreadyReported = 208
    /// `226 IM Used` — the server has fulfilled a `GET` request using instance manipulations.
    case IMUsed = 226

    //
    // Redirection - 3xx
    //

    /// `300 Multiple Choices` — multiple representations are available for the resource.
    case multipleChoices = 300
    /// `301 Moved Permanently` — the resource has been permanently moved to a new URL.
    case movedPermanently = 301
    /// `302 Found` — the resource is temporarily located at a different URL.
    case found = 302
    /// `303 See Other` — the response is found at a different URL using `GET`.
    case seeOther = 303
    /// `304 Not Modified` — the cached version is still current; no body is returned.
    case notModified = 304
    /// `305 Use Proxy` — the client must use the specified proxy to access the resource.
    case useProxy = 305
    /// `306 Switch Proxy` — no longer used; reserved.
    case switchProxy = 306
    /// `307 Temporary Redirect` — the resource is temporarily at another URL; repeat with the same method.
    case temporaryRedirect = 307
    /// `308 Permanent Redirect` — the resource has permanently moved; repeat with the same method.
    case permenantRedirect = 308

    //
    // Client Error - 4xx
    //

    /// `400 Bad Request` — the server cannot process the request due to malformed syntax.
    case badRequest = 400
    /// `401 Unauthorized` — authentication is required and has failed or not been provided.
    case unauthorized = 401
    /// `402 Payment Required` — reserved for future use.
    case paymentRequired = 402
    /// `403 Forbidden` — the server refuses to authorise the request.
    case forbidden = 403
    /// `404 Not Found` — the requested resource could not be found.
    case notFound = 404
    /// `405 Method Not Allowed` — the request method is not supported for this resource.
    case methodNotAllowed = 405
    /// `406 Not Acceptable` — the resource cannot be served in a format acceptable to the client.
    case notAcceptable = 406
    /// `407 Proxy Authentication Required` — the client must authenticate with a proxy.
    case proxyAuthenticationRequired = 407
    /// `408 Request Timeout` — the server timed out waiting for the request.
    case requestTimeout = 408
    /// `409 Conflict` — the request conflicts with the current state of the resource.
    case conflict = 409
    /// `410 Gone` — the resource has been permanently deleted.
    case gone = 410
    /// `411 Length Required` — the `Content-Length` header is missing.
    case lengthRequired = 411
    /// `412 Precondition Failed` — a condition in the request headers evaluated to false.
    case preconditionFailed = 412
    /// `413 Payload Too Large` — the request body exceeds the server's size limit.
    case payloadTooLarge = 413
    /// `414 URI Too Long` — the request URI is longer than the server will accept.
    case URITooLong = 414
    /// `415 Unsupported Media Type` — the request payload format is not supported.
    case unsupportedMediaType = 415
    /// `416 Range Not Satisfiable` — the range specified in `Range` cannot be fulfilled.
    case rangeNotSatisfiable = 416
    /// `417 Expectation Failed` — the `Expect` request-header field cannot be met.
    case expectationFailed = 417
    /// `418 I'm a Teapot` — the server refuses to brew coffee; it is a teapot (RFC 2324).
    case teapot = 418
    /// `421 Misdirected Request` — the request was directed at a server unable to produce a response.
    case misdirectedRequest = 421
    /// `422 Unprocessable Entity` — the request is well-formed but contains semantic errors.
    case unprocessableEntity = 422
    /// `423 Locked` — the resource being accessed is locked.
    case locked = 423
    /// `424 Failed Dependency` — the request failed because it depended on another failing request.
    case failedDependency = 424
    /// `426 Upgrade Required` — the client must switch to a different protocol.
    case upgradeRequired = 426
    /// `428 Precondition Required` — the origin server requires a conditional request.
    case preconditionRequired = 428
    /// `429 Too Many Requests` — the client has sent too many requests in a given window.
    ///
    /// - Note: When the response includes a `Retry-After` header, ``RetryModifier`` honours it automatically.
    case tooManyRequests = 429
    /// `431 Request Header Fields Too Large` — one or more header fields exceed the server's size limit.
    case requestHeaderFieldsTooLarge = 431
    /// `444 No Response` — the server closed the connection without sending a response (nginx extension).
    case noResponse = 444
    /// `451 Unavailable For Legal Reasons` — the resource is blocked for legal reasons.
    case unavailableForLegalReasons = 451
    /// `495 SSL Certificate Error` — the client provided an invalid SSL certificate (nginx extension).
    case SSLCertificateError = 495
    /// `496 SSL Certificate Required` — a client certificate is required but not provided (nginx extension).
    case SSLCertificateRequired = 496
    /// `497 HTTP Request Sent to HTTPS Port` — a plain-HTTP request was sent to an HTTPS port (nginx extension).
    case HTTPRequestSentToHTTPSPort = 497
    /// `499 Client Closed Request` — the client closed the connection before the server responded (nginx extension).
    case clientClosedRequest = 499

    //
    // Server Error - 5xx
    //

    /// `500 Internal Server Error` — the server encountered an unexpected condition.
    case internalServerError = 500
    /// `501 Not Implemented` — the server does not support the requested functionality.
    case notImplemented = 501
    /// `502 Bad Gateway` — the server received an invalid response from an upstream server.
    case badGateway = 502
    /// `503 Service Unavailable` — the server is temporarily unable to handle the request.
    ///
    /// - Note: When the response includes a `Retry-After` header, ``RetryModifier`` honours it automatically.
    case serviceUnavailable = 503
    /// `504 Gateway Timeout` — the server did not receive a timely response from an upstream server.
    case gatewayTimeout = 504
    /// `505 HTTP Version Not Supported` — the server does not support the HTTP version in the request.
    case HTTPVersionNotSupported = 505
    /// `506 Variant Also Negotiates` — content negotiation resulted in a circular reference.
    case variantAlsoNegotiates = 506
    /// `507 Insufficient Storage` — the server cannot store the representation needed to complete the request.
    case insufficientStorage = 507
    /// `508 Loop Detected` — the server detected an infinite loop while processing a WebDAV request.
    case loopDetected = 508
    /// `510 Not Extended` — further extensions to the request are required.
    case notExtended = 510
    /// `511 Network Authentication Required` — the client must authenticate to gain network access.
    case networkAuthenticationRequired = 511
}

// MARK: - Categories
extension StatusCode {

    /// Whether the status code falls in the 1xx informational range.
    public var isInformational: Bool {
        (100..<200).contains(rawValue)
    }

    /// Whether the status code falls in the 2xx success range.
    public var isSuccess: Bool {
        (200..<300).contains(rawValue)
    }

    /// Whether the status code falls in the 3xx redirection range.
    public var isRedirection: Bool {
        (300..<400).contains(rawValue)
    }

    /// Whether the status code falls in the 4xx client-error range.
    public var isClientError: Bool {
        (400..<500).contains(rawValue)
    }

    /// Whether the status code falls in the 5xx server-error range.
    public var isServerError: Bool {
        (500..<600).contains(rawValue)
    }
}

// MARK: - Custom string convertible
extension StatusCode: CustomStringConvertible {

    /// The numeric code followed by the canonical reason phrase, e.g. `"200 OK"`.
    public var description: String {

        switch self {
        case .unknown: "\(rawValue) Unknown"
        case .continue: "100 Continue"
        case .switchingProtocols: "101 Switching Protocols"
        case .processing: "102 Processing"
        case .ok: "200 OK"
        case .created: "201 Created"
        case .accepted: "202 Accepted"
        case .nonAuthoritativeInformation: "203 Non-Authoritative Information"
        case .noContent: "204 No Content"
        case .resetContent: "205 Reset Content"
        case .partialContent: "206 Partial Content"
        case .multiStatus: "207 Multi-Status"
        case .alreadyReported: "208 Already Reported"
        case .IMUsed: "226 IM Used"
        case .multipleChoices: "300 Multiple Choices"
        case .movedPermanently: "301 Moved Permanently"
        case .found: "302 Found"
        case .seeOther: "303 See Other"
        case .notModified: "304 Not Modified"
        case .useProxy: "305 Use Proxy"
        case .switchProxy: "306 Switch Proxy"
        case .temporaryRedirect: "307 Temporary Redirect"
        case .permenantRedirect: "308 Permanent Redirect"
        case .badRequest: "400 Bad Request"
        case .unauthorized: "401 Unauthorized"
        case .paymentRequired: "402 Payment Required"
        case .forbidden: "403 Forbidden"
        case .notFound: "404 Not Found"
        case .methodNotAllowed: "405 Method Not Allowed"
        case .notAcceptable: "406 Not Acceptable"
        case .proxyAuthenticationRequired: "407 Proxy Authentication Required"
        case .requestTimeout: "408 Request Timeout"
        case .conflict: "409 Conflict"
        case .gone: "410 Gone"
        case .lengthRequired: "411 Length Required"
        case .preconditionFailed: "412 Precondition Failed"
        case .payloadTooLarge: "413 Payload Too Large"
        case .URITooLong: "414 URI Too Long"
        case .unsupportedMediaType: "415 Unsupported Media Type"
        case .rangeNotSatisfiable: "416 Range Not Satisfiable"
        case .expectationFailed: "417 Expectation Failed"
        case .teapot: "418 I'm a Teapot"
        case .misdirectedRequest: "421 Misdirected Request"
        case .unprocessableEntity: "422 Unprocessable Entity"
        case .locked: "423 Locked"
        case .failedDependency: "424 Failed Dependency"
        case .upgradeRequired: "426 Upgrade Required"
        case .preconditionRequired: "428 Precondition Required"
        case .tooManyRequests: "429 Too Many Requests"
        case .requestHeaderFieldsTooLarge: "431 Request Header Fields Too Large"
        case .noResponse: "444 No Response"
        case .unavailableForLegalReasons: "451 Unavailable For Legal Reasons"
        case .SSLCertificateError: "495 SSL Certificate Error"
        case .SSLCertificateRequired: "496 SSL Certificate Required"
        case .HTTPRequestSentToHTTPSPort: "497 HTTP Request Sent to HTTPS Port"
        case .clientClosedRequest: "499 Client Closed Request"
        case .internalServerError: "500 Internal Server Error"
        case .notImplemented: "501 Not Implemented"
        case .badGateway: "502 Bad Gateway"
        case .serviceUnavailable: "503 Service Unavailable"
        case .gatewayTimeout: "504 Gateway Timeout"
        case .HTTPVersionNotSupported: "505 HTTP Version Not Supported"
        case .variantAlsoNegotiates: "506 Variant Also Negotiates"
        case .insufficientStorage: "507 Insufficient Storage"
        case .loopDetected: "508 Loop Detected"
        case .notExtended: "510 Not Extended"
        case .networkAuthenticationRequired: "511 Network Authentication Required"
        }
    }
}
