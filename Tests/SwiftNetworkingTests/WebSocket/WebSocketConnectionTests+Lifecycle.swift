import Foundation
import Testing
@testable import SwiftNetworking

extension `WebSocket layer` {

    @Suite
    struct Lifecycle {

        @Test
        func `the connection deallocates once the last reference is dropped`() async {

            let task = MockWebSocketNetworkTask(incoming: [.failure(.cancelled)])
            weak var weakConnection: WebSocketConnection<Incoming, Outgoing, MockWebSocketNetworkTask>?

            do {
                let connection = WebSocketConnection(
                    task: task,
                    sending: Outgoing.self,
                    receiving: Incoming.self
                )
                weakConnection = connection
                await connection.open()
            }

            for _ in 0..<10 {
                await Task.yield()
            }

            #expect(weakConnection == nil)
        }
    }
}
