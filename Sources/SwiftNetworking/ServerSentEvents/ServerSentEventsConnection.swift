import Foundation
import Synchronization

/// Manages a Server-Sent Events connection and delivers parsed ``ServerSentEvent`` values.
///
/// Create a connection through ``SessionClient/serverSentEvents(_:)`` and call ``open()``
/// to start receiving. Subscribe to ``events`` to process inbound events:
///
/// ```swift
/// let connection = try await client.serverSentEvents(PriceStreamRequest())
/// let stream = connection.events
///
/// await connection.open()
///
/// for try await event in stream {
///     let update = try event.decoded(PriceUpdate.self)
///     print(update)
/// }
/// ```
///
/// - SeeAlso: ``SessionClient/serverSentEvents(_:)``, ``ServerSentEvent``
public actor ServerSentEventsConnection<Transport: ServerSentEventsNetworkTask> {

    // MARK: - Properties
    private let task: Transport
    private var parser: ServerSentEventParser = ServerSentEventParser()
    private var isOpen: Bool

    private let eventsBroadcaster: ThrowingBroadcaster<ServerSentEvent> = ThrowingBroadcaster()
    private let receiveLoop: Mutex<Task<Void, Never>?> = Mutex(nil)
    private let lastEventIDLock: Mutex<ServerSentEvent.ID?> = Mutex(nil)

    /// An async stream of parsed SSE events.
    ///
    /// Finishes when the server closes the connection or when ``close()`` is called.
    /// Server-side errors are propagated as stream failures.
    public nonisolated var events: AsyncThrowingStream<ServerSentEvent, any Error> {
        eventsBroadcaster.subscribe()
    }

    /// The ID from the most recently received event with an `id:` field.
    ///
    /// Use this when reconnecting to pass as the `Last-Event-ID` header so the server
    /// can resume the stream from where it left off.
    public nonisolated var lastEventID: ServerSentEvent.ID? {
        lastEventIDLock.withLock { $0 }
    }

    /// The most recent lifecycle status of the underlying network task.
    public nonisolated var currentStatus: NetworkTaskStatus {
        task.currentStatus
    }

    // MARK: - Initializer

    /// Creates a connection wrapping an existing transport task.
    ///
    /// Prefer ``SessionClient/serverSentEvents(_:)`` over calling this initialiser directly.
    ///
    /// - Parameter task: The underlying ``ServerSentEventsNetworkTask`` to drive.
    public init(task: Transport) {

        self.task = task
        self.isOpen = false
    }

    // MARK: - Deinitializer
    deinit {

        receiveLoop.withLock { $0 }?.cancel()
        eventsBroadcaster.finish()
    }

    // MARK: - Lifecycle

    /// Starts the SSE connection and begins parsing events.
    ///
    /// Calling `open()` more than once is a no-op.
    public func open() {

        guard !isOpen else {
            return
        }

        isOpen = true
        task.resume()

        let events = task.events
        receiveLoop.withLock { loop in
            loop = Task {
                for await event in events {
                    switch event {
                    case let .line(line):
                        let dispatched = parser.consume(line)
                        lastEventIDLock.withLock { $0 = parser.lastEventID }
                        if let dispatched {
                            eventsBroadcaster.yield(dispatched)
                        }
                    case .completed:
                        eventsBroadcaster.finish()
                        return
                    case let .failed(error):
                        if error.isCancellation {
                            eventsBroadcaster.finish()
                        } else {
                            eventsBroadcaster.finish(throwing: error)
                        }
                        return
                    }
                }
                eventsBroadcaster.finish()
            }
        }
    }

    /// Closes the SSE connection and finishes the ``events`` stream.
    public func close() {

        teardown()
        task.cancel()
        eventsBroadcaster.finish()
    }
}

// MARK: - Teardown
private extension ServerSentEventsConnection {

    nonisolated func teardown() {

        receiveLoop.withLock { task in
            task?.cancel()
            task = nil
        }
    }
}
