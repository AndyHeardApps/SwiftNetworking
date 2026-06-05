import Foundation
import Network

/// A ``ReachabilitySource`` backed by `Network.framework`'s `NWPathMonitor`.
///
/// This is the default reachability source used by ``ConnectionMonitor/init()``. You rarely
/// need to instantiate it directly — use ``ConnectionMonitor/init()`` instead.
///
/// - SeeAlso: ``ConnectionMonitor``, ``ReachabilitySource``
public final class NWReachabilitySource: ReachabilitySource, @unchecked Sendable {

    // MARK: - Properties
    private let monitor: NWPathMonitor
    private let queue: DispatchQueue

    public let updates: AsyncStream<Reachability>

    // MARK: - Initializer
    public init() {

        let monitor = NWPathMonitor()
        self.monitor = monitor
        queue = DispatchQueue(label: "com.swiftnetworking.reachability")

        let (updates, continuation) = AsyncStream.makeStream(of: Reachability.self)
        self.updates = updates

        monitor.pathUpdateHandler = { path in
            continuation.yield(Self.map(path))
        }

        continuation.onTermination = { _ in
            monitor.cancel()
        }

        monitor.start(queue: queue)
    }
}

// MARK: - Mapping
extension NWReachabilitySource {

    static func map(_ path: NWPath) -> Reachability {

        guard path.status == .satisfied else {
            return .unreachable
        }

        return .reachable(interface(for: path))
    }

    private static func interface(for path: NWPath) -> Reachability.Interface? {

        if path.usesInterfaceType(.wifi) {
            return .wifi
        }

        if path.usesInterfaceType(.cellular) {
            return .cellular
        }

        if path.usesInterfaceType(.wiredEthernet) {
            return .wiredEthernet
        }

        if path.usesInterfaceType(.loopback) {
            return .loopback
        }

        return .other
    }
}
