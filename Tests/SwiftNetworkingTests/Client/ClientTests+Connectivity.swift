import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Connectivity {

        @Test
        func `a send waits until the monitor reports reachability`() async throws {

            let session = MockNetworkSession()
            session.enqueue(`Client layer`.okResponse())
            let source = MockReachabilitySource()
            let monitor = ConnectionMonitor(source)
            source.send(.unreachable)
            let client = SessionClient(session).waitingForConnectivity(monitor)

            let send = Task {
                try await client.send(Endpoint())
            }

            for _ in 0..<10 {
                await Task.yield()
            }
            #expect(session.capturedRequests.isEmpty)

            source.send(.reachable(.wifi))
            let _ = try await send.value

            #expect(session.capturedRequests.count == 1)
        }

        @Test
        func `connectivity composes with retry`() async throws {

            let session = MockNetworkSession()
            session.enqueue(.failure(.transport(URLError(.timedOut))))
            session.enqueue(`Client layer`.okResponse())
            let source = MockReachabilitySource()
            let monitor = ConnectionMonitor(source)
            source.send(.reachable(.wifi))
            let client = SessionClient(session)
                .waitingForConnectivity(monitor)
                .retry(RetryPolicy(maxRetries: 1))

            let response = try await client.send(Endpoint())

            #expect(response.statusCode == .ok)
            #expect(session.capturedRequests.count == 2)
        }
    }
}
