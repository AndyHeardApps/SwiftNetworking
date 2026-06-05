import Foundation

struct WaitForConnectivityModifier<Source: ReachabilitySource>: ClientModifier {

    // MARK: - Properties
    let monitor: ConnectionMonitor<Source>

    // MARK: - ClientModifier
    func intercept<Content: TransportBody>(
        _ request: PreparedRequest,
        next: ClientNext<Content>
    ) async throws(SwiftNetworkingError) -> Response<Content> {

        await monitor.waitUntilReachable()
        return try await next(request)
    }
}

// MARK: - DSL
extension Client {

    /// Delays each request until the network is reachable.
    ///
    /// Attach a ``ConnectionMonitor`` to suspend requests while the device is offline,
    /// automatically resuming once connectivity is restored:
    ///
    /// ```swift
    /// let monitor = ConnectionMonitor(source: NWPathMonitorReachabilitySource())
    /// let client = SessionClient(URLSessionNetworkSession())
    ///     .waitingForConnectivity(monitor)
    /// ```
    ///
    /// - Parameter monitor: A ``ConnectionMonitor`` that tracks network reachability.
    /// - Returns: A client that waits for connectivity before forwarding each request.
    ///
    /// - SeeAlso: ``ConnectionMonitor``
    public func waitingForConnectivity<Source: ReachabilitySource>(
        _ monitor: ConnectionMonitor<Source>
    ) -> some Client {
        modifier(WaitForConnectivityModifier(monitor: monitor))
    }
}
