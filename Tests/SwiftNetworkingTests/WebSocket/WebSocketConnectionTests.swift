import Foundation
import Synchronization
import Testing
@testable import SwiftNetworking

@Suite
struct `WebSocket layer` {
}

// MARK: - Outgoing
extension `WebSocket layer` {

    enum Outgoing: WebSocketOutgoingMessage {

        // MARK: Cases
        case subscribe(String)

        // MARK: Functions
        func encode() throws(SwiftNetworkingError) -> WebSocketMessage {

            switch self {
            case let .subscribe(channel):
                .text("sub:\(channel)")
            }
        }
    }
}

// MARK: - Incoming
extension `WebSocket layer` {

    enum Incoming: WebSocketIncomingMessage, Equatable {

        // MARK: Cases
        case tick(String)

        // MARK: Initializer
        init(_ message: WebSocketMessage) throws(SwiftNetworkingError) {

            let text = try String(message)

            guard text.hasPrefix("tick:") else {
                throw .invalidRequest("unexpected frame: \(text)")
            }

            self = .tick(String(text.dropFirst(5)))
        }
    }
}

// MARK: - Immediate clock
extension `WebSocket layer` {

    final class ImmediateClock: Clock, @unchecked Sendable {

        // MARK: Associated types
        typealias Duration = Swift.Duration
        typealias Instant = ContinuousClock.Instant

        // MARK: Properties
        private let base = ContinuousClock()
        private let recorded = Mutex<[Duration]>([])

        // MARK: Derived
        var slept: [Duration] {
            recorded.withLock { $0 }
        }

        var now: Instant {
            base.now
        }

        var minimumResolution: Duration {
            base.minimumResolution
        }

        // MARK: Functions
        func sleep(
            until deadline: Instant,
            tolerance: Duration?
        ) async throws {
            recorded.withLock { $0.append(base.now.duration(to: deadline)) }
        }
    }
}
