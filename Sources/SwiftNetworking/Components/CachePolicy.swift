
/// The caching behaviour for an HTTP request.
///
/// Maps directly to `URLRequest.CachePolicy`. Set a default on an entire ``Client``
/// with ``Client/cachePolicy(_:)``, or override it on individual requests with
/// ``Request/cachePolicy(_:)``.
///
/// ```swift
/// // Never return cached data — always go to the network.
/// let client = SessionClient(URLSessionNetworkSession())
///     .cachePolicy(.reloadIgnoringLocalCacheData)
/// ```
///
/// - SeeAlso: ``Client/cachePolicy(_:)``, ``Request/cachePolicy(_:)``
public enum CachePolicy: Sendable {

    // MARK: - Cases

    /// Uses the caching logic defined by the URL's protocol, typically honouring `Cache-Control` and `Expires` headers.
    ///
    /// This is the default behaviour when no policy is set.
    case useProtocolCachePolicy

    /// Always fetches from the network, ignoring any locally cached response.
    case reloadIgnoringLocalCacheData

    /// Fetches from the network and instructs intermediate proxies to ignore their caches too.
    ///
    /// - Important: This policy requires the protocol to support end-to-end revalidation. Most servers silently ignore the hint.
    case reloadIgnoringLocalAndRemoteCacheData

    /// Alias for ``reloadIgnoringLocalCacheData``.
    case reloadIgnoringCacheData

    /// Returns a cached response if one exists, regardless of age; loads from the network only if no cache entry is present.
    case returnCacheDataElseLoad

    /// Returns a cached response if one exists; never makes a network request.
    ///
    /// - Important: The request fails if no cached response is available.
    case returnCacheDataDontLoad

    /// Validates the cached response with the origin server, fetching fresh data only when the server says the cache is stale.
    case reloadRevalidatingCacheData
}

// MARK: - Custom string convertible
extension CachePolicy: CustomStringConvertible {

    /// The name of the policy case as a string.
    public var description: String {

        switch self {
        case .useProtocolCachePolicy:
            "useProtocolCachePolicy"
        case .reloadIgnoringLocalCacheData:
            "reloadIgnoringLocalCacheData"
        case .reloadIgnoringLocalAndRemoteCacheData:
            "reloadIgnoringLocalAndRemoteCacheData"
        case .reloadIgnoringCacheData:
            "reloadIgnoringCacheData"
        case .returnCacheDataElseLoad:
            "returnCacheDataElseLoad"
        case .returnCacheDataDontLoad:
            "returnCacheDataDontLoad"
        case .reloadRevalidatingCacheData:
            "reloadRevalidatingCacheData"
        }
    }
}
