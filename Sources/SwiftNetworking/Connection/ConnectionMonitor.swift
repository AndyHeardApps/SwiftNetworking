import Synchronization

/// Monitors network reachability and broadcasts state changes to all subscribers.
///
/// Use the default initialiser ``init()`` to get a live monitor backed by `Network.framework`.
/// Call ``start()`` (or ``waitUntilReachable()``, which calls it implicitly) to begin
/// monitoring:
///
/// ```swift
/// let monitor = ConnectionMonitor()
/// await monitor.start()
///
/// for await reachability in monitor.updates {
///     print(reachability.isReachable ? "online" : "offline")
/// }
/// ```
///
/// ``waitUntilReachable()`` suspends until the network is available — useful for gating
/// requests that should only run when online.
///
/// - SeeAlso: ``Reachability``, ``ReachabilitySource``, ``NWReachabilitySource``
public actor ConnectionMonitor<Source: ReachabilitySource> {

    // MARK: - Properties
    private let source: Source
    private let broadcaster: Broadcaster<Reachability> = Broadcaster()
    private let loop: Mutex<Task<Void, Never>?> = Mutex(nil)

    private var waiters: [CheckedContinuation<Void, Never>] = []
    private var _current: Reachability = .unreachable

    /// An async stream of reachability state changes.
    ///
    /// New subscribers immediately receive the latest known state (if one has been emitted)
    /// followed by all future updates.
    public nonisolated var updates: AsyncStream<Reachability> {
        broadcaster.subscribe()
    }

    /// The most recently observed reachability state.
    ///
    /// Starts as `.unreachable` until the monitor has been started and the first update arrives.
    public var current: Reachability {
        _current
    }

    // MARK: - Initializer

    /// Creates a monitor driven by the given ``ReachabilitySource``.
    ///
    /// Use ``init()`` instead when you want the default `Network.framework` source.
    ///
    /// - Parameter source: The source of reachability updates.
    public init(_ source: Source) {
        self.source = source
    }

    // MARK: - Deinitializer
    deinit {

        loop.withLock { $0 }?.cancel()
        broadcaster.finish()
    }

    // MARK: - Lifecycle

    /// Starts monitoring network reachability.
    ///
    /// Calling `start()` more than once is a no-op. ``waitUntilReachable()`` calls this
    /// implicitly, so you only need to call `start()` when you want to observe updates
    /// without blocking.
    public func start() {

        loop.withLock { task in
            guard task == nil else {
                return
            }

            let stream = source.updates
            let broadcaster = broadcaster
            task = Task { [weak self] in
                for await reachability in stream {
                    guard let self else {
                        break
                    }

                    await self.apply(reachability)
                }

                broadcaster.finish()
            }
        }
    }

    /// Suspends until the network is reachable, then returns.
    ///
    /// Starts the monitor automatically if it has not already been started. Returns
    /// immediately if the network is already reachable.
    public func waitUntilReachable() async {

        start()

        if _current.isReachable {
            return
        }

        await withCheckedContinuation { continuation in
            waiters.append(continuation)
        }
    }
}

// MARK: - Loop
extension ConnectionMonitor {

    private func apply(_ reachability: Reachability) {

        _current = reachability
        broadcaster.yield(reachability)

        guard reachability.isReachable else {
            return
        }

        let resumed = waiters
        waiters = []

        for waiter in resumed {
            waiter.resume()
        }
    }
}

// MARK: - Live source
extension ConnectionMonitor where Source == NWReachabilitySource {

    /// Creates a monitor backed by `Network.framework`'s `NWPathMonitor`.
    public init() {
        self.init(NWReachabilitySource())
    }
}
