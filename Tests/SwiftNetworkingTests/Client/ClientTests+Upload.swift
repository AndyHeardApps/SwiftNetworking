import Foundation
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Upload {

        @Test
        func `upload data routes to the upload task`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let payload = Data("payload".utf8)

            _ = try await SessionClient(session)
                .send(Endpoint().method(.post).upload(payload))

            let uploads = session.capturedUploads

            #expect(uploads.count == 1)

            guard case let .data(captured) = uploads.first else {
                Issue.record("Expected an in-memory upload body")
                return
            }
            #expect(captured == payload)

            guard case .upload = session.capturedRequests.first?.body else {
                Issue.record("Expected request body to be .upload")
                return
            }
        }

        @Test
        func `upload file routes to the upload task`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())
            let url = URL(fileURLWithPath: "/tmp/avatar.png")

            _ = try await SessionClient(session)
                .send(Endpoint().method(.put).upload(file: url))

            let uploads = session.capturedUploads

            #expect(uploads.count == 1)

            guard case let .file(captured) = uploads.first else {
                Issue.record("Expected a file upload body")
                return
            }
            #expect(captured == url)
        }

        @Test
        func `upload composes with a decoder`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse(body: Data(#"{"id":7}"#.utf8)))

            let response = try await SessionClient(session)
                .send(Endpoint().method(.post).upload(Data()).decode(User.self))

            #expect(response.content == User(id: 7))
            #expect(session.capturedUploads.count == 1)
        }

        @Test
        func `outer upload wins over an inner body`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())

            _ = try await SessionClient(session)
                .send(Endpoint().method(.post).body(["k": 1] as [String: Any]).upload(Data("up".utf8)))

            #expect(session.capturedUploads.count == 1)

            guard case .upload = session.capturedRequests.first?.body else {
                Issue.record("Expected the upload to win")
                return
            }
        }

        @Test
        func `outer body wins over an inner upload`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())

            _ = try await SessionClient(session)
                .send(Endpoint().method(.post).upload(Data("up".utf8)).body(["k": 1] as [String: Any]))

            #expect(session.capturedUploads.isEmpty)

            guard case .inline = session.capturedRequests.first?.body else {
                Issue.record("Expected the inline body to win")
                return
            }
        }

        @Test
        func `plain request uses the data task`() async throws {

            let session = MockNetworkSession()
            session.enqueue(okResponse())

            _ = try await SessionClient(session).send(Endpoint())

            #expect(session.capturedUploads.isEmpty)
        }
    }
}

// MARK: - User
extension `Client layer`.Upload {

    private struct User: Codable, Equatable {

        // MARK: Properties
        let id: Int
    }
}
