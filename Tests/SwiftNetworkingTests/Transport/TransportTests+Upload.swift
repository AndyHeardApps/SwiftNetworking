import Foundation
import Testing
@testable import SwiftNetworking

extension `Transport layer` {

    @Suite
    struct Upload {

        // MARK: - Helpers
        private static func okResponse() -> Response<Data> {
            Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            )
        }

        @Test
        func `initial status is created`() {

            let task = MockUploadNetworkTask(result: .success(Self.okResponse()))

            #expect(task.currentStatus == .created)
        }

        @Test
        func `successful response transitions to completed`() async throws {

            let task = MockUploadNetworkTask(result: .success(Self.okResponse()))
            task.resume()
            _ = try await task.response()

            #expect(task.currentStatus == .completed)
        }

        @Test
        func `failed response transitions to failed`() async {

            let task = MockUploadNetworkTask(result: .failure(.transport(URLError(.timedOut))))
            task.resume()

            do {
                _ = try await task.response()
                Issue.record("Expected response() to throw")
            } catch {
                #expect(task.currentStatus == .failed)
            }
        }

        @Test
        func `cancel before response throws transport error`() async {

            let task = MockUploadNetworkTask(result: .success(Self.okResponse()))
            task.cancel()

            await #expect(throws: SwiftNetworkingError.self) {
                try await task.response()
            }
        }

        @Test
        func `status stream emits transitions in order`() async throws {

            let task = MockUploadNetworkTask(result: .success(Self.okResponse()))
            async let statuses: [NetworkTaskStatus] = {
                var collected: [NetworkTaskStatus] = []

                for await status in task.status {
                    collected.append(status)
                }

                return collected
            }()
            task.resume()
            _ = try await task.response()
            let collected = await statuses

            #expect(collected == [.created, .running, .completed])
        }

        @Test
        func `data upload reaches response and maps the result`() async throws {

            let session = MockNetworkSession()
            session.enqueue(Response(
                statusCode: .created,
                headers: Headers(),
                content: Data("ok".utf8)
            ))
            let request = PreparedRequest(url: BaseURL(
                scheme: "https",
                host: "api.example.com"
            ))

            let task = session.uploadTask(
                for: request,
                from: .data(Data("payload".utf8))
            )
            task.resume()
            let response = try await task.response()

            #expect(response.statusCode == .created)
            #expect(response.content == Data("ok".utf8))
        }

        @Test
        func `file upload reaches response and maps the result`() async throws {

            let session = MockNetworkSession()
            session.enqueue(Response(
                statusCode: .ok,
                headers: Headers(),
                content: Data()
            ))
            let request = PreparedRequest(url: BaseURL(
                scheme: "https",
                host: "api.example.com"
            ))

            let task = session.uploadTask(
                for: request,
                from: .file(URL(fileURLWithPath: "/tmp/a.bin"))
            )
            task.resume()
            let response = try await task.response()

            #expect(response.statusCode == .ok)
        }
    }
}
