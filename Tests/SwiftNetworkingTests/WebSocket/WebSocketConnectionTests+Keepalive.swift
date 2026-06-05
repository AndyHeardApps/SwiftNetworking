import Foundation
import Testing
@testable import SwiftNetworking

extension `WebSocket layer` {

    @Suite
    struct Keepalive {

        @Test
        func `a missed pong closes the connection and finishes the stream`() async {

            let task = MockWebSocketNetworkTask(dropPongs: true)
            let clock = ImmediateClock()
            let keepalive = WebSocketKeepalive(
                interval: .seconds(1),
                timeout: .seconds(1)
            )
            let connection = WebSocketConnection(
                task: task,
                sending: Outgoing.self,
                receiving: Incoming.self,
                keepalive: keepalive,
                clock: clock
            )

            await connection.open()
            await #expect(throws: SwiftNetworkingError.self) {
                for try await _ in connection.messages {}
            }

            #expect(task.currentStatus == .cancelled)
            #expect(task.pingCount >= 1)
        }
    }
}
