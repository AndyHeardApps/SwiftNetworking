/// A source of network reachability change events.
///
/// Conform to `ReachabilitySource` to provide a custom reachability backend for testing or
/// alternative network monitoring frameworks. The built-in implementation is
/// ``NWReachabilitySource``, which is used automatically by ``ConnectionMonitor/init()``.
///
/// - SeeAlso: ``ConnectionMonitor``, ``NWReachabilitySource``
public protocol ReachabilitySource: Sendable {

    // MARK: - Properties

    /// An async stream of reachability state changes.
    ///
    /// Yields a new ``Reachability`` value each time the network state changes.
    var updates: AsyncStream<Reachability> { get }
}
