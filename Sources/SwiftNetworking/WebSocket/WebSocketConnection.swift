import Foundation
import Synchronization

/// Manages a full-duplex WebSocket connection with typed messages and optional keepalive pings.
///
/// Create a connection through ``SessionClient/webSocket(_:sending:receiving:keepalive:)`` and
/// call ``open()`` to start receiving. Subscribe to ``messages`` to process inbound frames and
/// call ``send(_:)`` to transmit:
///
/// ```swift
/// let connection = try await client.webSocket(
///     ChatRequest(),
///     sending: ChatMessage.self,
///     receiving: ChatEvent.self
/// )
/// await connection.open()
///
/// for try await event in connection.messages {
///     print(event)
/// }
/// ```
///
/// Pass a ``WebSocketKeepalive`` at creation time to send automatic pings and close the
/// connection if the server stops responding.
///
/// - SeeAlso: ``SessionClient/webSocket(_:sending:receiving:keepalive:)``, ``WebSocketKeepalive``
public actor WebSocketConnection<
    Incoming: WebSocketIncomingMessage,
    Outgoing: WebSocketOutgoingMessage,
    Transport: WebSocketNetworkTask
> {

    // MARK: - Properties
    private let task: Transport
    private let keepalive: WebSocketKeepalive?
    private let clock: any Clock<Duration>
    private let messagesBroadcaster: ThrowingBroadcaster<Incoming> = ThrowingBroadcaster()
    private let eventsBroadcaster: Broadcaster<WebSocketTaskEvent> = Broadcaster()

    private let receiveLoop: Mutex<Task<Void, Never>?> = Mutex(nil)
    private let keepaliveLoop: Mutex<Task<Void, Never>?> = Mutex(nil)
    private let eventsLoop: Mutex<Task<Void, Never>?> = Mutex(nil)

    private var isOpen: Bool = false

    /// An async stream of decoded inbound messages.
    ///
    /// Finishes when the connection closes. Decoding errors from `Incoming.init(_:)` are
    /// propagated as stream failures.
    public nonisolated var messages: AsyncThrowingStream<Incoming, any Error> {
        messagesBroadcaster.subscribe()
    }

    /// An async stream of raw WebSocket lifecycle events.
    ///
    /// Use this to observe when the handshake succeeds or the connection closes.
    /// - SeeAlso: ``WebSocketTaskEvent``
    public nonisolated var events: AsyncStream<WebSocketTaskEvent> {
        eventsBroadcaster.subscribe()
    }

    /// The most recent lifecycle status of the underlying network task.
    public nonisolated var currentStatus: NetworkTaskStatus {
        task.currentStatus
    }

    // MARK: - Initializer

    /// Creates a connection wrapping an existing transport task.
    ///
    /// Prefer ``SessionClient/webSocket(_:sending:receiving:keepalive:)`` over calling this
    /// initialiser directly.
    ///
    /// - Parameters:
    ///   - task: The underlying ``WebSocketNetworkTask`` to drive.
    ///   - sending: The outbound message type.
    ///   - receiving: The inbound message type.
    ///   - keepalive: Optional keepalive configuration. `nil` disables automatic pings.
    ///   - clock: The clock used for keepalive intervals. Defaults to `ContinuousClock`.
    public init(
        task: Transport,
        sending: Outgoing.Type,
        receiving: Incoming.Type,
        keepalive: WebSocketKeepalive? = nil,
        clock: any Clock<Duration> = ContinuousClock()
    ) {

        self.task = task
        self.keepalive = keepalive
        self.clock = clock
    }

    // MARK: - Deinitializer
    deinit {

        receiveLoop.withLock { $0 }?.cancel()
        keepaliveLoop.withLock { $0 }?.cancel()
        eventsLoop.withLock { $0 }?.cancel()
        messagesBroadcaster.finish()
        eventsBroadcaster.finish()
    }

    // MARK: - Lifecycle

    /// Opens the WebSocket connection and begins receiving messages.
    ///
    /// Calling `open()` more than once is a no-op — the connection is opened at most once.
    public func open() {

        guard !isOpen else {
            return
        }

        isOpen = true
        task.resume()

        let task = task
        let messagesBroadcaster = messagesBroadcaster
        receiveLoop.withLock { loop in
            loop = Task {
                while !Task.isCancelled {
                    do throws(SwiftNetworkingError) {
                        let raw = try await task.receive()
                        messagesBroadcaster.yield(try Incoming(raw))
                    } catch {
                        if error.isCancellation {
                            messagesBroadcaster.finish()
                        } else {
                            messagesBroadcaster.finish(throwing: error)
                        }
                        return
                    }
                }
            }
        }

        let events = task.events
        let eventsBroadcaster = eventsBroadcaster
        eventsLoop.withLock { loop in
            loop = Task {
                for await event in events {
                    eventsBroadcaster.yield(event)
                }

                eventsBroadcaster.finish()
            }
        }

        guard let keepalive else {
            return
        }

        keepaliveLoop.withLock { loop in
            loop = Task { [weak self, clock] in
                while !Task.isCancelled {
                    do {
                        try await clock.sleep(for: keepalive.interval)
                    } catch {
                        return
                    }

                    guard let self else {
                        return
                    }

                    guard await self.keepaliveTick(keepalive) else {
                        return
                    }
                }
            }
        }
    }

    /// Closes the connection with the given close code.
    ///
    /// Tears down all background loops, sends the close frame, and finishes the ``messages``
    /// stream. No further messages are delivered after `close()` returns.
    ///
    /// - Parameters:
    ///   - code: The close code to include in the close frame. Defaults to `.normalClosure`.
    ///   - reason: Optional reason data to include in the close frame.
    public func close(
        with code: WebSocketCloseCode = .normalClosure,
        reason: Data? = nil
    ) {

        teardown()
        task.close(
            with: code,
            reason: reason
        )
        messagesBroadcaster.finish()
    }

    // MARK: - Messaging

    /// Encodes and sends a message over the connection.
    ///
    /// - Parameter message: The typed outbound message to encode and send.
    /// - Throws: ``SwiftNetworkingError`` if encoding fails or the underlying send fails.
    public func send(_ message: Outgoing) async throws(SwiftNetworkingError) {
        try await task.send(message.encode())
    }

    /// Sends a ping and awaits the pong.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the ping fails or the connection is closed.
    public func ping() async throws(SwiftNetworkingError) {
        try await task.sendPing()
    }
}

// MARK: - Loops
private extension WebSocketConnection {

    func keepaliveTick(_ keepalive: WebSocketKeepalive) async -> Bool {

        if await pingSucceeds(within: keepalive.timeout) {
            return true
        }

        teardown()
        task.close(
            with: keepalive.closeCode,
            reason: nil
        )
        messagesBroadcaster.finish(throwing: SwiftNetworkingError.transport(URLError(.timedOut)))
        return false
    }

    func pingSucceeds(within timeout: Duration) async -> Bool {

        await withTaskGroup(of: Bool.self) { group in
            group.addTask { [task] in
                do {
                    try await task.sendPing()
                    return true
                } catch {
                    return false
                }
            }

            group.addTask { [clock] in
                try? await clock.sleep(for: timeout)
                return false
            }

            let first = await group.next() ?? false
            group.cancelAll()
            return first
        }
    }

    func teardown() {

        receiveLoop.withLock { task in
            task?.cancel()
            task = nil
        }
        keepaliveLoop.withLock { task in
            task?.cancel()
            task = nil
        }
    }
}
