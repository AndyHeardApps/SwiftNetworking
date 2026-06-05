import Foundation
import Synchronization
import SwiftNetworking

/// A `WebSocketNetworkTask` implementation returned by ``MockNetworkSession`` for WebSocket requests.
///
/// Access the most recently created instance via ``MockNetworkSession/lastWebSocketTask`` after
/// your code opens a WebSocket connection. Use `sentMessages` and `pingCount` for assertions,
/// and `emit(_:)` to push server-side events mid-test.
///
/// ```swift
/// let connection = try await client.webSocket(StockFeedRequest())
/// await connection.open()
///
/// // Verify the client sent a subscription message
/// let task = session.lastWebSocketTask!
/// #expect(task.sentMessages.first == .text(#"{"action":"subscribe"}"#))
///
/// // Simulate a server close
/// task.emit(.closed(.normalClosure, reason: nil))
/// ```
public final class MockWebSocketNetworkTask: WebSocketNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let lock = NSLock()

    private var incoming: [Result<WebSocketMessage, SwiftNetworkingError>]
    private let dropPongs: Bool

    private var _sentMessages: [WebSocketMessage] = []
    private var _pingCount = 0
    private var closed = false

    private var receiveHold: CheckedContinuation<Void, Never>?
    private var pingHold: CheckedContinuation<Void, Never>?

    private let statusLock: Mutex<NetworkTaskStatus>
    private let eventsContinuation: AsyncStream<WebSocketTaskEvent>.Continuation

    public let events: AsyncStream<WebSocketTaskEvent>

    public var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    /// All messages sent by the client through this task, in the order they were sent.
    public var sentMessages: [WebSocketMessage] {
        lock.withLock { _sentMessages }
    }

    /// The number of times the client called `sendPing()` on this task.
    public var pingCount: Int {
        lock.withLock { _pingCount }
    }

    // MARK: - Initializer
    init(
        incoming: [Result<WebSocketMessage, SwiftNetworkingError>] = [],
        dropPongs: Bool = false
    ) {

        self.incoming = incoming
        self.dropPongs = dropPongs
        statusLock = Mutex(.created)
        (events, eventsContinuation) = AsyncStream.makeStream()
    }

    // MARK: - Lifecycle
    public func resume() {
        transition(to: .running)
    }

    public func close(
        with code: WebSocketCloseCode,
        reason: Data?
    ) {

        let (heldReceive, heldPing) = lock.withLock {
            () -> (CheckedContinuation<Void, Never>?, CheckedContinuation<Void, Never>?) in
            closed = true
            let held = (receiveHold, pingHold)
            receiveHold = nil
            pingHold = nil
            return held
        }

        heldReceive?.resume()
        heldPing?.resume()
        transition(to: .cancelled)
        eventsContinuation.yield(.closed(code, reason: reason))
        eventsContinuation.finish()
    }

    // MARK: - Messaging
    public func send(_ message: WebSocketMessage) async throws(SwiftNetworkingError) {
        lock.withLock { _sentMessages.append(message) }
    }

    public func receive() async throws(SwiftNetworkingError) -> WebSocketMessage {

        let next: Result<WebSocketMessage, SwiftNetworkingError>? = lock.withLock {
            incoming.isEmpty ? nil : incoming.removeFirst()
        }

        if let next {
            return try next.get()
        }

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let resumeNow = lock.withLock { () -> Bool in
                guard !closed else { return true }
                receiveHold = continuation
                return false
            }

            if resumeNow {
                continuation.resume()
            }
        }

        throw .transport(URLError(.cancelled))
    }

    public func sendPing() async throws(SwiftNetworkingError) {

        let shouldDrop = lock.withLock { () -> Bool in
            _pingCount += 1
            return dropPongs
        }

        guard shouldDrop else {
            return
        }

        await withTaskCancellationHandler {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                let resumeNow = lock.withLock { () -> Bool in
                    guard !closed else { return true }
                    pingHold = continuation
                    return false
                }

                if resumeNow {
                    continuation.resume()
                }
            }
        } onCancel: {
            let held = lock.withLock { () -> CheckedContinuation<Void, Never>? in
                let continuation = pingHold
                pingHold = nil
                return continuation
            }

            held?.resume()
        }
    }

    // MARK: - Events

    /// Injects a server-side event into the task's event stream.
    ///
    /// Use this to simulate server-initiated events — such as a remote close or a connection
    /// state change — while the ``WebSocketConnection`` actor is active.
    ///
    /// - Parameter event: The `WebSocketTaskEvent` to deliver.
    public func emit(_ event: WebSocketTaskEvent) {
        eventsContinuation.yield(event)
    }

    // MARK: - Lifecycle
    private func transition(to newStatus: NetworkTaskStatus) {

        statusLock.withLock { current in
            switch current {
            case .cancelled, .completed, .failed:
                return
            default:
                current = newStatus
            }
        }
    }
}
