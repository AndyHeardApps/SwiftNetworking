import Foundation
import Synchronization
import SwiftNetworking

/// A `ServerSentEventsNetworkTask` implementation returned by ``MockNetworkSession`` for SSE requests.
///
/// Returned indirectly via ``MockNetworkSession/serverSentEventsTask(for:)`` — you do not typically
/// interact with it directly in tests. Use ``MockServerSentEventsScript`` to configure the event
/// sequence, and ``MockNetworkSession/lastServerSentEventsTask`` to access it post-creation.
public final class MockServerSentEventsNetworkTask: ServerSentEventsNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let statusLock: Mutex<NetworkTaskStatus> = Mutex(.created)

    public let events: AsyncStream<ServerSentEventsTaskEvent>

    public var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(lines: [Result<String, SwiftNetworkingError>] = []) {

        events = AsyncStream { continuation in
            for line in lines {
                switch line {
                case let .success(value):
                    continuation.yield(.line(value))
                case let .failure(error):
                    continuation.yield(.failed(error))
                    continuation.finish()
                    return
                }
            }

            continuation.yield(.completed)
            continuation.finish()
        }
    }

    // MARK: - Lifecycle
    public func resume() {
        transition(to: .running)
    }

    public func cancel() {
        transition(to: .cancelled)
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
