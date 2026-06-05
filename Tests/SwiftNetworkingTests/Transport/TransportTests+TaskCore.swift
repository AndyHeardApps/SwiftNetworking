import Foundation
import Synchronization
import Testing
@testable import SwiftNetworking

extension `Transport layer` {

    @Suite
    struct TaskCore {

        // MARK: - Helpers
        private static func completingCore(
            content: Data = Data()
        ) -> URLSessionTaskCore<Data> {

            URLSessionTaskCore { _ in
                .init(
                    perform: { Response(
                        statusCode: .ok,
                        headers: Headers(),
                        content: content
                    ) },
                    onCancel: {}
                )
            }
        }

        @Test
        func `resume drives status to completed without awaiting response`() async throws {

            let core = Self.completingCore()

            core.resume()

            var collected: [NetworkTaskStatus] = []

            for await status in core.status {
                collected.append(status)
            }

            #expect(collected == [.created, .running, .completed])
        }

        @Test
        func `response returns the value after resume already started the work`() async throws {

            let core = Self.completingCore(content: Data("payload".utf8))

            core.resume()
            let response = try await core.response()

            #expect(response.content == Data("payload".utf8))
            #expect(core.currentStatus == .completed)
        }

        @Test
        func `response alone starts the work and returns the value`() async throws {

            let core = Self.completingCore(content: Data("only-response".utf8))

            let response = try await core.response()

            #expect(response.content == Data("only-response".utf8))
            #expect(core.currentStatus == .completed)
        }

        @Test
        func `cancel transitions to cancelled and invokes the cancel hook`() async {

            let cancelled = Mutex(false)
            let core = URLSessionTaskCore<Data> { _ in
                .init(
                    perform: {
                        try? await Task.sleep(for: .seconds(10))
                        return Response(
                            statusCode: .ok,
                            headers: Headers(),
                            content: Data()
                        )
                    },
                    onCancel: { cancelled.withLock { $0 = true } }
                )
            }

            core.resume()
            core.cancel()

            #expect(core.currentStatus == .cancelled)
            #expect(cancelled.withLock { $0 })
        }

        @Test
        func `a failing perform transitions to failed and rethrows`() async {

            let core = URLSessionTaskCore<Data> { _ in
                .init(
                    perform: { () async throws(SwiftNetworkingError) -> Response<Data> in
                        throw .transport(URLError(.timedOut))
                    },
                    onCancel: {}
                )
            }

            core.resume()

            await #expect(throws: SwiftNetworkingError.self) {
                try await core.response()
            }

            #expect(core.currentStatus == .failed)
        }

        // MARK: - Resource timeout
        @Test
        func `a perform exceeding the deadline times out and cancels`() async {

            let cancelled = Mutex(false)
            let core = URLSessionTaskCore<Data>(resourceTimeout: .milliseconds(10)) { _ in
                .init(
                    perform: {
                        try? await Task.sleep(for: .seconds(10))
                        return Response(
                            statusCode: .ok,
                            headers: Headers(),
                            content: Data()
                        )
                    },
                    onCancel: { cancelled.withLock { $0 = true } }
                )
            }

            core.resume()

            await #expect(throws: SwiftNetworkingError.self) {
                try await core.response()
            }

            #expect(core.currentStatus == .failed)
            #expect(cancelled.withLock { $0 })
        }

        @Test
        func `a fast perform completes within the deadline`() async throws {

            let core = URLSessionTaskCore<Data>(resourceTimeout: .seconds(10)) { _ in
                .init(
                    perform: { Response(
                        statusCode: .ok,
                        headers: Headers(),
                        content: Data("ok".utf8)
                    ) },
                    onCancel: {}
                )
            }

            let response = try await core.response()

            #expect(response.content == Data("ok".utf8))
            #expect(core.currentStatus == .completed)
        }
    }
}
