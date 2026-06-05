@testable import SwiftNetworking

final class MockReachabilitySource: ReachabilitySource, @unchecked Sendable {

    // MARK: - Properties
    private let continuation: AsyncStream<Reachability>.Continuation

    let updates: AsyncStream<Reachability>

    // MARK: - Initializer
    init() {
        (updates, continuation) = AsyncStream.makeStream()
    }

    // MARK: - Scripting
    func send(_ reachability: Reachability) {
        continuation.yield(reachability)
    }

    func finish() {
        continuation.finish()
    }
}
