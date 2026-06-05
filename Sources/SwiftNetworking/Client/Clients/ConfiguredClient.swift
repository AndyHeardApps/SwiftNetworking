import Foundation

/// A ``Client`` that overrides the upstream client's ``ConfigurationValues``.
///
/// Created by ``Client/configuration(_:_:)`` and its convenience wrappers; do not
/// construct this directly.
@usableFromInline
struct ConfiguredClient<Upstream: Client>: Client {

    // MARK: - Properties
    @usableFromInline
    let upstream: Upstream
    @usableFromInline
    let configuration: ConfigurationValues

    // MARK: - Initializer
    @usableFromInline
    init(
        upstream: Upstream,
        configuration: ConfigurationValues
    ) {
        self.upstream = upstream
        self.configuration = configuration
    }

    // MARK: - Client
    @usableFromInline
    func _execute(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<Data> {
        try await upstream._execute(request)
    }

    @usableFromInline
    func _executeDownload(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<URL> {
        try await upstream._executeDownload(request)
    }

    @usableFromInline
    var _configuration: ConfigurationValues {
        configuration
    }
}

// MARK: - DSL
extension Client {

    /// Sets a configuration value on this client using a key path.
    ///
    /// All requests sent through the returned client will use this configuration unless
    /// overridden per-request with ``Request/configuration(_:value:)-3t4rl``.
    ///
    /// - Parameters:
    ///   - keyPath: A writable key path into ``ConfigurationValues``.
    ///   - value: The value to set.
    /// - Returns: A client with the updated configuration.
    public func configuration<Value>(
        _ keyPath: WritableKeyPath<ConfigurationValues, Value>,
        _ value: Value
    ) -> some Client {

        var configuration = _configuration
        configuration[keyPath: keyPath] = value
        return ConfiguredClient(
            upstream: self,
            configuration: configuration
        )
    }

    /// Sets the base URL prepended to every request sent through this client.
    ///
    /// ```swift
    /// let client = SessionClient(URLSessionNetworkSession())
    ///     .baseURL(#url("https://api.example.com"))
    /// ```
    ///
    /// - Parameter url: The base URL to prepend.
    /// - Returns: A client with the base URL configured.
    ///
    /// - SeeAlso: ``Request/baseURL(_:)``
    public func baseURL(_ url: BaseURL) -> some Client {
        configuration(
            \.baseURL,
            url
        )
    }

    /// Sets headers applied to every request sent through this client.
    ///
    /// Per-request headers set with ``Request/headers(_:)-9xqhz`` are merged on top of these defaults.
    ///
    /// - Parameter headers: The default headers to apply.
    /// - Returns: A client with the default headers configured.
    ///
    /// - SeeAlso: ``Request/headers(_:)-9xqhz``
    public func defaultHeaders(_ headers: Headers) -> some Client {
        configuration(
            \.headers,
            headers
        )
    }

    /// Sets the request timeout for all requests sent through this client.
    ///
    /// Individual requests can override this with ``Request/timeout(_:)``.
    ///
    /// - Parameter duration: The maximum time to wait for a response.
    /// - Returns: A client with the timeout configured.
    ///
    /// - SeeAlso: ``Request/timeout(_:)``, ``resourceTimeout(_:)``
    public func timeout(_ duration: Duration) -> some Client {
        configuration(
            \.timeout,
            duration
        )
    }

    /// Sets the default cache policy for all requests sent through this client.
    ///
    /// Individual requests can override this with ``Request/cachePolicy(_:)``.
    ///
    /// - Parameter policy: The caching behaviour to apply.
    /// - Returns: A client with the cache policy configured.
    ///
    /// - SeeAlso: ``Request/cachePolicy(_:)``
    public func cachePolicy(_ policy: CachePolicy) -> some Client {
        configuration(
            \.cachePolicy,
            policy
        )
    }

    /// Sets query parameters appended to every request sent through this client.
    ///
    /// Per-request query parameters set with ``Request/query(_:)-3i0xs`` are merged on top.
    ///
    /// - Parameter query: The default query parameters to apply.
    /// - Returns: A client with the default query configured.
    ///
    /// - SeeAlso: ``Request/query(_:)-3i0xs``
    public func defaultQuery(_ query: Query) -> some Client {
        configuration(
            \.query,
            query
        )
    }

    /// Sets the redirect policy for all requests sent through this client.
    ///
    /// Individual requests can override this with ``Request/redirects(_:)``.
    ///
    /// - Parameter policy: The redirect behaviour to apply.
    /// - Returns: A client with the redirect policy configured.
    ///
    /// - SeeAlso: ``Request/redirects(_:)``, ``RedirectPolicy``
    public func redirects(_ policy: RedirectPolicy) -> some Client {
        configuration(
            \.redirectPolicy,
            policy
        )
    }

    /// Sets the resource timeout — the maximum total time allowed for each transfer.
    ///
    /// This is the client-level default; individual requests can override it with
    /// ``Request/resourceTimeout(_:)``.
    ///
    /// - Parameter duration: The maximum duration for a complete transfer.
    /// - Returns: A client with the resource timeout configured.
    ///
    /// - SeeAlso: ``Request/resourceTimeout(_:)``, ``timeout(_:)``
    public func resourceTimeout(_ duration: Duration) -> some Client {
        configuration(
            \.resourceTimeout,
            duration
        )
    }
}
