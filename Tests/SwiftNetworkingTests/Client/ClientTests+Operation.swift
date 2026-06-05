import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Operation {

        @Test
        func `value decodes like send`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse(body: Data(#"{"id":7}"#.utf8)))

            let operation = SessionClient(session)
                .task(Endpoint().decode(User.self))

            let response = try await operation.value

            #expect(response.statusCode == .ok)
            #expect(response.content == User(id: 7))
        }

        @Test
        func `value surfaces a transport error`() async {

            let session = MockNetworkSession()
            session.enqueue(.transport(URLError(.timedOut)))

            let operation = SessionClient(session).task(Endpoint())

            await #expect(throws: SwiftNetworkingError.self) {
                try await operation.value
            }
        }

        @Test
        func `progress stream forwards transfer snapshots`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            session.scriptProgress([
                TransferProgress(
                    bytesReceived: 50,
                    totalBytesExpected: 100
                ),
                TransferProgress(
                    bytesReceived: 100,
                    totalBytesExpected: 100
                )
            ])

            let operation = SessionClient(session).task(Endpoint())

            var snapshots: [TransferProgress] = []

            for await snapshot in operation.progress {
                snapshots.append(snapshot)
            }

            _ = try await operation.value

            #expect(snapshots.count == 2)
            #expect(snapshots.last?.fractionCompleted == 1)
        }

        @Test
        func `status stream finishes after completion`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())

            let operation = SessionClient(session).task(Endpoint())

            var statuses: [NetworkTaskStatus] = []

            for await status in operation.status {
                statuses.append(status)
            }

            _ = try await operation.value

            #expect(statuses.contains(.completed))
        }

        @Test
        func `cancel surfaces a cancellation error`() async {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            session.holdUntilCancel()

            let operation = SessionClient(session).task(Endpoint())
            operation.cancel()

            await #expect(throws: SwiftNetworkingError.self) {
                try await operation.value
            }
        }

        @Test
        func `render error surfaces via value`() async {

            let session = MockNetworkSession()
            session.enqueue(okResponse())

            let operation = SessionClient(session)
                .task(Endpoint().method(.post).body(AlwaysFailsEncoding()))

            await #expect(throws: SwiftNetworkingError.self) {
                try await operation.value
            }
        }
    }
}

// MARK: - User
extension `Client layer`.Operation {

    private struct User: Codable, Equatable {

        // MARK: Properties
        let id: Int
    }
}

// MARK: - Always fails encoding
extension `Client layer`.Operation {

    private struct AlwaysFailsEncoding: Encodable {

        // MARK: Functions
        func encode(to encoder: any Encoder) throws {

            throw EncodingError.invalidValue(
                "",
                .init(
                    codingPath: [],
                    debugDescription: "intentional"
                )
            )
        }
    }
}
