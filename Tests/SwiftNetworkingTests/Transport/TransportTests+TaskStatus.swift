import Foundation
import Testing
@testable import SwiftNetworking

extension `Transport layer` {

    @Suite
    struct `Task status` {

        @Test
        func `initial status is created`() {

            let task = MockDataNetworkTask(result: .success(Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )))

            #expect(task.currentStatus == .created)
        }

        @Test
        func `resume transitions to running`() {

            let task = MockDataNetworkTask(result: .success(Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )))
            task.resume()

            #expect(task.currentStatus == .running)
        }

        @Test
        func `successful response transitions to completed`() async throws {

            let task = MockDataNetworkTask(result: .success(Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )))
            task.resume()
            let _ = try await task.response()

            #expect(task.currentStatus == .completed)
        }

        @Test
        func `failed response transitions to failed`() async {

            let task = MockDataNetworkTask(result: .failure(.transport(URLError(.timedOut))))
            task.resume()

            do {
                let _ = try await task.response()
                Issue.record("Expected response() to throw")
            } catch {
                #expect(task.currentStatus == .failed)
            }
        }

        @Test
        func `cancel transitions to cancelled`() {

            let task = MockDataNetworkTask(result: .success(Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )))
            task.cancel()

            #expect(task.currentStatus == .cancelled)
        }

        @Test
        func `cancel before response throws transport error`() async {

            let task = MockDataNetworkTask(result: .success(Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )))
            task.cancel()

            await #expect(throws: SwiftNetworkingError.self) {
                try await task.response()
            }
        }

        @Test
        func `status stream emits transitions in order`() async throws {

            let task = MockDataNetworkTask(result: .success(Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )))
            async let statuses: [NetworkTaskStatus] = {
                var collected: [NetworkTaskStatus] = []

                for await status in task.status {
                    collected.append(status)
                }

                return collected
            }()
            task.resume()
            let _ = try await task.response()
            let collected = await statuses

            #expect(collected == [.created, .running, .completed])
        }
    }
}
