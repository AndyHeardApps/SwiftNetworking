import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct Streaming {
}

// MARK: - Broadcaster
extension Streaming {

    @Suite
    struct Broadcasting {

        @Test
        func `every subscriber receives every value`() async {

            let broadcaster = Broadcaster<Int>()
            let first = broadcaster.subscribe()
            let second = broadcaster.subscribe()

            broadcaster.yield(1)
            broadcaster.yield(2)
            broadcaster.finish()

            var firstReceived: [Int] = []
            for await value in first {
                firstReceived.append(value)
            }

            var secondReceived: [Int] = []
            for await value in second {
                secondReceived.append(value)
            }

            #expect(firstReceived == [1, 2])
            #expect(secondReceived == [1, 2])
        }

        @Test
        func `a late subscriber receives the latest value first`() async {

            let broadcaster = Broadcaster<Int>()
            broadcaster.yield(1)
            broadcaster.yield(2)

            let late = broadcaster.subscribe()
            broadcaster.yield(3)
            broadcaster.finish()

            var received: [Int] = []
            for await value in late {
                received.append(value)
            }

            #expect(received == [2, 3])
        }

        @Test
        func `subscribing after finish replays the latest value then ends`() async {

            let broadcaster = Broadcaster<Int>()
            broadcaster.yield(7)
            broadcaster.finish()

            let stream = broadcaster.subscribe()

            var received: [Int] = []
            for await value in stream {
                received.append(value)
            }

            #expect(received == [7])
        }

        @Test
        func `the broadcaster deallocates once the last reference is dropped`() async {

            weak var weakBroadcaster: Broadcaster<Int>?

            do {
                let broadcaster = Broadcaster<Int>()
                weakBroadcaster = broadcaster
                let _ = broadcaster.subscribe()
                broadcaster.yield(1)
            }

            for _ in 0..<10 {
                await Task.yield()
            }

            #expect(weakBroadcaster == nil)
        }
    }
}

// MARK: - Throwing broadcaster
extension Streaming {

    @Suite
    struct ThrowingBroadcasting {

        @Test
        func `every subscriber receives every value`() async throws {

            let broadcaster = ThrowingBroadcaster<Int>()
            let first = broadcaster.subscribe()
            let second = broadcaster.subscribe()

            broadcaster.yield(1)
            broadcaster.yield(2)
            broadcaster.finish()

            var firstReceived: [Int] = []
            for try await value in first {
                firstReceived.append(value)
            }

            var secondReceived: [Int] = []
            for try await value in second {
                secondReceived.append(value)
            }

            #expect(firstReceived == [1, 2])
            #expect(secondReceived == [1, 2])
        }

        @Test
        func `finishing with an error propagates to every subscriber`() async {

            let broadcaster = ThrowingBroadcaster<Int>()
            let first = broadcaster.subscribe()
            let second = broadcaster.subscribe()

            broadcaster.finish(throwing: SwiftNetworkingError.transport(URLError(.timedOut)))

            await #expect(throws: SwiftNetworkingError.self) {
                for try await _ in first {}
            }

            await #expect(throws: SwiftNetworkingError.self) {
                for try await _ in second {}
            }
        }

        @Test
        func `consumed values are not replayed to a late subscriber`() async throws {

            let broadcaster = ThrowingBroadcaster<Int>()
            broadcaster.yield(1)

            let late = broadcaster.subscribe()
            broadcaster.yield(2)
            broadcaster.finish()

            var received: [Int] = []
            for try await value in late {
                received.append(value)
            }

            #expect(received == [2])
        }

        @Test
        func `subscribing after a terminal error re-delivers it`() async {

            let broadcaster = ThrowingBroadcaster<Int>()
            broadcaster.finish(throwing: SwiftNetworkingError.transport(URLError(.timedOut)))

            let late = broadcaster.subscribe()

            await #expect(throws: SwiftNetworkingError.self) {
                for try await _ in late {}
            }
        }
    }
}
