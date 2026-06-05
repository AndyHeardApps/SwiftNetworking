import Testing
@testable import SwiftNetworking

@Suite
struct `Connection monitoring` {

    @Test
    func `updates forwards source values in order`() async {

        let source = MockReachabilitySource()
        let monitor = ConnectionMonitor(source)

        await monitor.start()
        let updates = monitor.updates
        source.send(.reachable(.wifi))
        source.send(.unreachable)
        source.send(.reachable(.cellular))
        source.finish()

        var received: [Reachability] = []
        for await value in updates {
            received.append(value)
        }

        #expect(
            received == [
                .reachable(.wifi),
                .unreachable,
                .reachable(.cellular)
            ]
        )
    }

    @Test
    func `multiple update listeners each observe every sample`() async {

        let source = MockReachabilitySource()
        let monitor = ConnectionMonitor(source)

        await monitor.start()
        let first = monitor.updates
        let second = monitor.updates
        source.send(.reachable(.wifi))
        source.send(.unreachable)
        source.finish()

        var firstReceived: [Reachability] = []
        for await value in first {
            firstReceived.append(value)
        }

        var secondReceived: [Reachability] = []
        for await value in second {
            secondReceived.append(value)
        }

        #expect(firstReceived == [.reachable(.wifi), .unreachable])
        #expect(secondReceived == [.reachable(.wifi), .unreachable])
    }

    @Test
    func `current tracks the latest sample`() async {

        let source = MockReachabilitySource()
        let monitor = ConnectionMonitor(source)

        await monitor.start()
        var iterator = monitor.updates.makeAsyncIterator()
        source.send(.reachable(.wifi))
        source.send(.unreachable)
        let _ = await iterator.next()
        let _ = await iterator.next()

        #expect(await monitor.current == .unreachable)
    }

    @Test
    func `waitUntilReachable returns immediately when already reachable`() async {

        let source = MockReachabilitySource()
        let monitor = ConnectionMonitor(source)

        await monitor.start()
        var iterator = monitor.updates.makeAsyncIterator()
        source.send(.reachable(.wifi))
        let _ = await iterator.next()

        await monitor.waitUntilReachable()

        #expect(await monitor.current.isReachable)
    }

    @Test
    func `waitUntilReachable resumes when a later sample becomes reachable`() async {

        let source = MockReachabilitySource()
        let monitor = ConnectionMonitor(source)
        source.send(.unreachable)

        let waiter = Task {
            await monitor.waitUntilReachable()
        }

        source.send(.reachable(.wifi))
        await waiter.value

        #expect(await monitor.current.isReachable)
    }

    @Test
    func `multiple waiters all resume on a single transition`() async {

        let source = MockReachabilitySource()
        let monitor = ConnectionMonitor(source)
        source.send(.unreachable)
        await monitor.start()

        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<8 {
                group.addTask {
                    await monitor.waitUntilReachable()
                }
            }

            source.send(.reachable(.wifi))
            await group.waitForAll()
        }

        #expect(await monitor.current.isReachable)
    }

    @Test
    func `start is idempotent`() async {

        let source = MockReachabilitySource()
        let monitor = ConnectionMonitor(source)

        await monitor.start()
        await monitor.start()
        var iterator = monitor.updates.makeAsyncIterator()
        source.send(.reachable(.wifi))
        source.send(.unreachable)

        let first = await iterator.next()
        let second = await iterator.next()

        #expect(first == .reachable(.wifi))
        #expect(second == .unreachable)
    }

    @Test
    func `the monitor deallocates once the last reference is dropped`() async {

        let source = MockReachabilitySource()
        weak var weakMonitor: ConnectionMonitor<MockReachabilitySource>?

        do {
            let monitor = ConnectionMonitor(source)
            weakMonitor = monitor
            await monitor.start()
            source.send(.reachable(.wifi))
        }

        for _ in 0..<10 {
            await Task.yield()
        }

        #expect(weakMonitor == nil)
    }
}
