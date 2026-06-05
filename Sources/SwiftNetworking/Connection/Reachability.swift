/// The current network reachability state.
///
/// Delivered by ``ConnectionMonitor/updates`` when the network state changes. Use
/// ``isReachable`` as a quick boolean check, or inspect the associated ``Interface``
/// to distinguish Wi-Fi from cellular:
///
/// ```swift
/// let monitor = ConnectionMonitor()
/// await monitor.start()
///
/// for await reachability in monitor.updates {
///     if case .reachable(.some(.wifi)) = reachability {
///         print("on Wi-Fi")
///     }
/// }
/// ```
///
/// - SeeAlso: ``ConnectionMonitor``
public enum Reachability: Sendable, Hashable {

    // MARK: - Cases

    /// The network is reachable, optionally on the given interface type.
    case reachable(Interface?)

    /// The network is not reachable.
    case unreachable
}

// MARK: - Interface
extension Reachability {

    /// The network interface type over which the device is reachable.
    public enum Interface: Sendable, Hashable {

        // MARK: - Cases

        /// A Wi-Fi connection.
        case wifi

        /// A cellular data connection.
        case cellular

        /// A wired Ethernet connection.
        case wiredEthernet

        /// The loopback interface.
        case loopback

        /// An interface type not covered by the other cases.
        case other
    }
}

// MARK: - Derived
extension Reachability {

    /// `true` when the network is reachable on any interface.
    public var isReachable: Bool {

        switch self {
        case .reachable:
            true
        case .unreachable:
            false
        }
    }
}
