import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Cancellation {

        @Test
        func `a request completes even when its operation handle is dropped`() async {

            let session = MockNetworkSession()
            session.enqueue(okResponse())

            let status: AsyncStream<NetworkTaskStatus>

            do {
                let operation = SessionClient(session).task(Endpoint())
                status = operation.status
            }

            var statuses: [NetworkTaskStatus] = []

            for await sample in status {
                statuses.append(sample)
            }

            #expect(statuses.last == .completed)
        }
    }
}
