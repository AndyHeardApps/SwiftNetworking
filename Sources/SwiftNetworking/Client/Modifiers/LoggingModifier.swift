import Foundation
import os

struct LoggingModifier: ClientModifier {

    // MARK: - Static properties
    static let defaultRedactedKeys: Set<Headers.Key> = [.authorization, "Cookie", "Set-Cookie"]

    // MARK: - Properties
    let detail: LogDetail
    let redactedKeys: Set<Headers.Key>
    let sink: @Sendable (String) -> Void

    // MARK: - ClientModifier
    func intercept<Content: TransportBody>(
        _ request: PreparedRequest,
        next: ClientNext<Content>
    ) async throws(SwiftNetworkingError) -> Response<Content> {

        let prefix = request.id.map { "[\($0)] " } ?? ""

        if let message = requestMessage(request) {
            sink(prefixed(
                message,
                with: prefix
            ))
        }

        do {
            let response = try await next(request)

            if let message = responseMessage(response) {
                sink(prefixed(
                message,
                with: prefix
            ))
            }

            return response
        } catch {
            if detail.contains(.errors) {
                sink(prefixed(
                    "error: \(error)",
                    with: prefix
                ))
            }

            throw error
        }
    }

    private func prefixed(
        _ message: String,
        with prefix: String
    ) -> String {

        guard !prefix.isEmpty else {
            return message
        }

        return message
            .components(separatedBy: "\n")
            .map { prefix + $0 }
            .joined(separator: "\n")
    }
}

// MARK: - Message building
extension LoggingModifier {

    private func requestMessage(_ request: PreparedRequest) -> String? {

        var lines: [String] = []

        if detail.contains(.requestLine) {
            let url = request.url?.description ?? ""
            let path = request.path?.description ?? ""
            lines.append("→ \(request.method) \(url)\(path)")

            if let query = request.query {
                lines.append("query: \(query)")
            }
        }

        if
            detail.contains(.requestHeaders),
            let headers = request.headers
        {
            lines.append("headers: \(redacted(headers))")
        }

        if
            detail.contains(.requestBody),
            let body = request.body
        {
            switch body {
            case let .inline(data):
                lines.append("body: \(String(decoding: data, as: UTF8.self))")
            case let .upload(.data(data)):
                lines.append("upload: \(data.count) bytes")
            case let .upload(.file(url)):
                lines.append("upload: \(url.path)")
            }
        }

        return lines.isEmpty ? nil : lines.joined(separator: "\n")
    }

    private func responseMessage<Content: TransportBody>(_ response: Response<Content>) -> String? {

        var lines: [String] = []

        if detail.contains(.responseStatus) {
            lines.append("← \(response.statusCode)")
        }

        if detail.contains(.responseHeaders) {
            lines.append("headers: \(redacted(response.headers))")
        }

        if detail.contains(.responseBody) {
            lines.append("body: \(response.content.transportDescription)")
        }

        return lines.isEmpty ? nil : lines.joined(separator: "\n")
    }

    private func redacted(_ headers: Headers) -> String {

        let lines = headers.headers.map { header -> String in
            guard redactedKeys.contains(header.key) else {
                return header.description
            }

            return "\(header.key.rawValue): <redacted>"
        }

        guard !lines.isEmpty else {
            return "Headers { (empty) }"
        }

        return "Headers {\n\(lines.joined(separator: "\n").inset(by: 1))\n}"
    }
}

// MARK: - DSL
extension Client {

    /// Adds request and response logging to this client.
    ///
    /// By default, all details are logged using `os.Logger`. The `Authorization`, `Cookie`,
    /// and `Set-Cookie` headers are always redacted to prevent credentials leaking into logs.
    ///
    /// ```swift
    /// let client = SessionClient(URLSessionNetworkSession())
    ///     .baseURL(#url("https://api.example.com"))
    ///     .logging(.request)
    /// ```
    ///
    /// - Parameters:
    ///   - detail: Which parts of the request/response to log. Defaults to ``LogDetail/all``.
    ///   - redactedKeys: Additional header keys to redact. `Authorization`, `Cookie`,
    ///     and `Set-Cookie` are always redacted.
    ///   - sink: The output destination for log messages. Defaults to `os.Logger`.
    /// - Returns: A client with logging applied.
    ///
    /// - SeeAlso: ``LogDetail``
    public func logging(
        _ detail: LogDetail = .all,
        redacting redactedKeys: Set<Headers.Key> = [],
        to sink: @escaping @Sendable (String) -> Void = {
            Logger.swiftNetworking.log("\($0, privacy: .public)")
        }
    ) -> some Client {

        modifier(
            LoggingModifier(
                detail: detail,
                redactedKeys: LoggingModifier.defaultRedactedKeys.union(redactedKeys),
                sink: sink
            )
        )
    }
}

/// Controls which parts of a request/response cycle are included in log output.
///
/// Pass to ``Client/logging(_:redacting:to:)`` to tune verbosity. Individual flags can be
/// combined using set-literal syntax:
///
/// ```swift
/// // Log only the request line and response status code
/// client.logging([.requestLine, .responseStatus])
///
/// // Log full request including body; suppress response
/// client.logging(.request)
/// ```
public struct LogDetail: OptionSet, Sendable, Hashable {

    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// Logs the request method, URL, and query parameters.
    public static let requestLine = LogDetail(rawValue: 1 << 0)

    /// Logs the outgoing request headers (sensitive keys are redacted).
    public static let requestHeaders = LogDetail(rawValue: 1 << 1)

    /// Logs the serialised request body.
    public static let requestBody = LogDetail(rawValue: 1 << 2)

    /// Logs the response status code.
    public static let responseStatus = LogDetail(rawValue: 1 << 3)

    /// Logs the response headers (sensitive keys are redacted).
    public static let responseHeaders = LogDetail(rawValue: 1 << 4)

    /// Logs the response body.
    public static let responseBody = LogDetail(rawValue: 1 << 5)

    /// Logs any error thrown during the request.
    public static let errors = LogDetail(rawValue: 1 << 6)

    /// Logs the full outgoing request: line, headers, and body.
    public static let request: LogDetail = [.requestLine, .requestHeaders, .requestBody]

    /// Logs the full incoming response: status, headers, and body.
    public static let response: LogDetail = [.responseStatus, .responseHeaders, .responseBody]

    /// Logs everything — request, response, and errors.
    public static let all: LogDetail = [.request, .response, .errors]
}
