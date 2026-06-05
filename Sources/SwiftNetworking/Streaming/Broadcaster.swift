import Synchronization

/// A multicast broadcaster that fans out values to all current subscribers.
///
/// `Broadcaster` is the internal engine behind ``ConnectionMonitor/updates`` and similar
/// observation streams. Each call to ``subscribe()`` returns an independent `AsyncStream`
/// that receives every value yielded after subscription, plus the most recently yielded
/// value immediately on subscription (if one exists).
///
/// - SeeAlso: ``ThrowingBroadcaster``
public final class Broadcaster<Element: Sendable>: Sendable {

    // MARK: - Properties
    private let state: Mutex<State> = Mutex(State())

    // MARK: - Initializer
    public init() {}

    // MARK: - Subscribing

    /// Returns a new `AsyncStream` that receives all future values.
    ///
    /// If a value was previously yielded, the subscriber receives it immediately before
    /// any future values. If the broadcaster has already finished, the stream is also
    /// finished immediately.
    public func subscribe() -> AsyncStream<Element> {

        let (stream, continuation) = AsyncStream.makeStream(of: Element.self)

        let id: Int? = state.withLock { state in

            if let latest = state.latest {
                continuation.yield(latest)
            }

            guard !state.isFinished else {
                continuation.finish()
                return nil
            }

            let id = state.nextID
            state.nextID += 1
            state.subscribers[id] = continuation
            return id
        }

        guard let id else {
            return stream
        }

        continuation.onTermination = { [weak self] _ in
            self?.state.withLock { $0.subscribers[id] = nil }
        }

        return stream
    }

    // MARK: - Emitting

    /// Broadcasts `element` to all current subscribers and stores it as the latest value.
    public func yield(_ element: Element) {

        let continuations: [AsyncStream<Element>.Continuation] = state.withLock { state in

            guard !state.isFinished else {
                return []
            }

            state.latest = element
            return Array(state.subscribers.values)
        }

        for continuation in continuations {
            continuation.yield(element)
        }
    }

    /// Finishes all subscriber streams, signalling that no further values will arrive.
    public func finish() {

        let continuations: [AsyncStream<Element>.Continuation] = state.withLock { state in

            guard !state.isFinished else {
                return []
            }

            state.isFinished = true
            let continuations = Array(state.subscribers.values)
            state.subscribers.removeAll()
            return continuations
        }

        for continuation in continuations {
            continuation.finish()
        }
    }
}

// MARK: - State
private extension Broadcaster {

    struct State {

        // MARK: Properties
        var subscribers: [Int: AsyncStream<Element>.Continuation] = [:]
        var nextID: Int = 0
        var latest: Element?
        var isFinished: Bool = false
    }
}
