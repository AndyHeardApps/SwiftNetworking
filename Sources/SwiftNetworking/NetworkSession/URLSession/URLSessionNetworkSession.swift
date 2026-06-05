import Foundation
import os

/// A ``NetworkSession`` backed by `URLSession`.
///
/// This is the standard production implementation of ``NetworkSession``. Construct one
/// from any configured `URLSession` and pass it to ``SessionClient``:
///
/// ```swift
/// let session = URLSession(configuration: .default)
/// let client = SessionClient(URLSessionNetworkSession(session: session))
/// ```
///
/// Certificate pinning can be enabled via the `pinning` parameter:
///
/// ```swift
/// let client = SessionClient(URLSessionNetworkSession(pinning: myCertPinning))
/// ```
///
/// - SeeAlso: ``SessionClient``, ``NetworkSession``, ``CertificatePinning``
public struct URLSessionNetworkSession: NetworkSession {

    // MARK: - Properties
    @usableFromInline
    let session: URLSession

    @usableFromInline
    let pinning: CertificatePinning?

    // MARK: - Initializer
    /// Creates a network session backed by the given `URLSession`.
    ///
    /// - Parameters:
    ///   - session: The `URLSession` to use. Defaults to `.shared`.
    ///   - pinning: An optional ``CertificatePinning`` strategy. `nil` disables pinning.
    public init(
        session: URLSession = .shared,
        pinning: CertificatePinning? = nil
    ) {
        self.session = session
        self.pinning = pinning
    }

    // MARK: - Tasks
    public func dataTask(for request: PreparedRequest) -> some DataNetworkTask {

        URLSessionDataNetworkTask(
            urlRequest: Self.makeURLRequest(from: request),
            session: session,
            resourceTimeout: request.resourceTimeout,
            redirectPolicy: request.redirectPolicy,
            pinning: pinning
        )
    }

    public func uploadTask(
        for request: PreparedRequest,
        from body: UploadBody
    ) -> some UploadNetworkTask {

        URLSessionUploadNetworkTask(
            urlRequest: Self.makeURLRequest(from: request),
            body: body,
            session: session,
            resourceTimeout: request.resourceTimeout,
            redirectPolicy: request.redirectPolicy,
            pinning: pinning
        )
    }

    public func downloadTask(for request: PreparedRequest) -> some DownloadNetworkTask {

        downloadTask(
            source: .request(Self.makeURLRequest(from: request)),
            resourceTimeout: request.resourceTimeout,
            redirectPolicy: request.redirectPolicy
        )
    }

    /// Creates a download task that resumes a previously cancelled download.
    ///
    /// Obtain `resumeData` from ``DownloadOperation/cancelProducingResumeData()``.
    ///
    /// - Parameter resumeData: The resume data returned by a prior cancellation.
    /// - Returns: A task that continues the download from where it left off.
    public func downloadTask(resumingFrom resumeData: Data) -> some DownloadNetworkTask {
        downloadTask(source: .resume(resumeData))
    }

    public func webSocketTask(for request: PreparedRequest) -> some WebSocketNetworkTask {

        URLSessionWebSocketNetworkTask(
            urlRequest: Self.makeURLRequest(from: request),
            session: session,
            pinning: pinning
        )
    }

    public func serverSentEventsTask(for request: PreparedRequest) -> some ServerSentEventsNetworkTask {

        URLSessionServerSentEventsNetworkTask(
            urlRequest: Self.makeURLRequest(from: request),
            session: session,
            pinning: pinning
        )
    }

    private func downloadTask(
        source: URLSessionDownloadNetworkTask.Source,
        resourceTimeout: Duration? = nil,
        redirectPolicy: RedirectPolicy? = nil
    ) -> URLSessionDownloadNetworkTask {

        URLSessionDownloadNetworkTask(
            source: source,
            session: session,
            resourceTimeout: resourceTimeout,
            redirectPolicy: redirectPolicy,
            pinning: pinning
        )
    }
}

// MARK: - URLRequest assembly
extension URLSessionNetworkSession {

    static func makeURLRequest(
        from request: borrowing PreparedRequest
    ) -> Result<URLRequest, SwiftNetworkingError> {

        guard let baseURL = request.url else {
            return .failure(.invalidRequest("the request is missing a base URL"))
        }

        var components = URLComponents()
        components.scheme = baseURL.scheme
        components.host = baseURL.host
        components.port = baseURL.port.map { Int($0) }

        let pathComponents = (baseURL.path?.pathComponents ?? []) + (request.path?.pathComponents ?? [])

        if !pathComponents.isEmpty {
            components.path = "/" + pathComponents.joined(separator: "/")
        }

        if let query = request.query {
            let items = query.queryItems.flatMap { item -> [URLQueryItem] in
                guard
                    let values = item.values,
                    !values.isEmpty
                else {
                    return [URLQueryItem(
                        name: item.key,
                        value: nil
                    )]
                }

                return values.map {
                    URLQueryItem(
                        name: item.key,
                        value: $0
                    )
                }
            }

            if !items.isEmpty {
                components.queryItems = items
            }
        }

        guard let url = components.url else {
            return .failure(.invalidRequest("could not construct a URL from the request components"))
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.description

        if case let .inline(data) = request.body {
            if request.method == .get {
                Logger.swiftNetworking
                    .warning("a body was attached to a GET request and will be dropped")
            } else {
                urlRequest.httpBody = data
            }
        }

        if let timeoutInterval = request.timeoutInterval {
            urlRequest.timeoutInterval = TimeInterval(timeoutInterval.components.seconds) +
                TimeInterval(timeoutInterval.components.attoseconds) / 1e18
        }

        if let cachePolicy = request.cachePolicy {
            urlRequest.cachePolicy = cachePolicy.urlRequestCachePolicy
        }

        for header in request.headers?.headers ?? [] {
            urlRequest.setValue(
                header.values.joined(separator: ", "),
                forHTTPHeaderField: header.key.rawValue
            )
        }

        return .success(urlRequest)
    }
}

// MARK: - Cache policy bridging
private extension CachePolicy {

    var urlRequestCachePolicy: URLRequest.CachePolicy {

        switch self {
        case .useProtocolCachePolicy:
            .useProtocolCachePolicy
        case .reloadIgnoringLocalCacheData:
            .reloadIgnoringLocalCacheData
        case .reloadIgnoringLocalAndRemoteCacheData:
            .reloadIgnoringLocalAndRemoteCacheData
        case .reloadIgnoringCacheData:
            .reloadIgnoringLocalCacheData
        case .returnCacheDataElseLoad:
            .returnCacheDataElseLoad
        case .returnCacheDataDontLoad:
            .returnCacheDataDontLoad
        case .reloadRevalidatingCacheData:
            .reloadRevalidatingCacheData
        }
    }
}
