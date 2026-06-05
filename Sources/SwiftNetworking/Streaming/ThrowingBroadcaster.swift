import Synchronization

/// A multicast broadcaster that fans out values to all current subscribers, with support
/// for finishing the stream with an error.
///
/// `ThrowingBroadcaster` is the internal engine behind ``WebSocketConnection/messages`` and
/// ``ServerSentEventsConnection/events``. Each call to ``subscribe()`` returns an independent
/// `AsyncThrowingStream`.
///
/// - SeeAlso: ``Broadcaster``
public final class ThrowingBroadcaster<Element: Sendable>: Sendable {

    // MARK: - Properties
    private let state: Mutex<State> = Mutex(State())

    // MARK: - Initializer
    public init() {}

    // MARK: - Subscribing

    /// Returns a new `AsyncThrowingStream` that receives all future values.
    ///
    /// If the broadcaster has already finished (with or without an error), the returned
    /// stream reflects that terminal state immediately.
    public func subscribe() -> AsyncThrowingStream<Element, any Error> {

        let (stream, continuation) = AsyncThrowingStream.makeStream(of: Element.self)

        let id: Int? = state.withLock { state in

            switch state.terminal {
            case .finished:
                continuation.finish()
                return nil
            case let .failed(error):
                continuation.finish(throwing: error)
                return nil
            case nil:
                let id = state.nextID
                state.nextID += 1
                state.subscribers[id] = continuation
                return id
            }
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

    /// Broadcasts `element` to all current subscribers.
    public func yield(_ element: Element) {

        let continuations: [AsyncThrowingStream<Element, any Error>.Continuation] = state.withLock { state in

            guard state.terminal == nil else {
                return []
            }

            return Array(state.subscribers.values)
        }

        for continuation in continuations {
            continuation.yield(element)
        }
    }

    /// Finishes all subscriber streams.
    ///
    /// - Parameter error: If non-`nil`, all subscribers receive this error as a stream failure.
    ///   If `nil`, the stream finishes normally.
    public func finish(throwing error: (any Error)? = nil) {

        let continuations: [AsyncThrowingStream<Element, any Error>.Continuation] = state.withLock { state in

            guard state.terminal == nil else {
                return []
            }

            state.terminal = error.map(State.Terminal.failed) ?? .finished
            let continuations = Array(state.subscribers.values)
            state.subscribers.removeAll()
            return continuations
        }

        for continuation in continuations {
            continuation.finish(throwing: error)
        }
    }
}

// MARK: - State
private extension ThrowingBroadcaster {

    struct State {

        // MARK: Properties
        var subscribers: [Int: AsyncThrowingStream<Element, any Error>.Continuation] = [:]
        var nextID: Int = 0
        var terminal: Terminal?
    }
}

// MARK: - Terminal
private extension ThrowingBroadcaster.State {

    enum Terminal {

        // MARK: Cases
        case finished
        case failed(any Error)
    }
}
