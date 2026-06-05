import Foundation
import Synchronization
import Testing
@testable import SwiftNetworking

extension `Client layer` {

    @Suite
    struct Download {

        // MARK: - Helpers
        private static func fileResponse(
            statusCode: StatusCode = .ok,
            url: URL = URL(fileURLWithPath: "/tmp/download.bin")
        ) -> Response<URL> {
            Response(
                statusCode: statusCode,
                headers: Headers(),
                content: url
            )
        }

        private static func stagedFile(
            contents: String = "file-contents"
        ) throws -> URL {

            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
            try Data(contents.utf8).write(to: url)
            return url
        }

        @Test
        func `download routes to the download task and returns the file URL`() async throws {

            let session = MockNetworkSession()
            let fileURL = URL(fileURLWithPath: "/tmp/report.pdf")
            session.enqueueDownload(Self.fileResponse(url: fileURL))

            let captured = try await SessionClient(session).download(Endpoint()) { $0 }

            #expect(captured == fileURL)
            #expect(session.capturedDownloads.count == 1)
        }

        @Test
        func `a retry modifier retries a failed download`() async throws {

            let session = MockNetworkSession()
            session.enqueueDownload(.transport(URLError(.timedOut)))
            session.enqueueDownload(Self.fileResponse())
            let client = SessionClient(session).retry(RetryPolicy(maxRetries: 3))

            let captured = try await client.download(Endpoint()) { $0 }

            #expect(captured == URL(fileURLWithPath: "/tmp/download.bin"))
            #expect(session.capturedDownloads.count == 2)
        }

        @Test
        func `a logging modifier logs the download`() async throws {

            let session = MockNetworkSession()
            session.enqueueDownload(Self.fileResponse(url: URL(fileURLWithPath: "/tmp/big.zip")))
            let captured = Mutex<[String]>([])
            let client = SessionClient(session).logging(.all) { line in
                captured.withLock { $0.append(line) }
            }

            let _ = try await client.download(Endpoint()) { _ in }

            #expect(captured.withLock { $0 }.contains { $0.contains("/tmp/big.zip") })
        }

        @Test
        func `per-request auth refreshes and resends once on a 401`() async throws {

            let session = MockNetworkSession()
            session.enqueueDownload(Self.fileResponse(statusCode: .unauthorized))
            session.enqueueDownload(Self.fileResponse())
            let provider = MockAuthenticationProvider()

            let _ = try await SessionClient(session)
                .download(Endpoint().authenticated(by: provider)) { _ in }

            #expect(provider.authenticateCallCount == 2)
            #expect(provider.refreshCallCount == 1)
            #expect(session.capturedDownloads.count == 2)
        }

        @Test
        func `to destination moves the downloaded file`() async throws {

            let source = try Self.stagedFile()
            let destination = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
            defer { try? FileManager.default.removeItem(at: destination) }

            let session = MockNetworkSession()
            session.enqueueDownload(Response(
                statusCode: .ok,
                headers: Headers(),
                content: source
            ))

            let response = try await SessionClient(session).download(
                Endpoint(),
                to: destination
            )

            #expect(response.content == destination)
            #expect(FileManager.default.fileExists(atPath: destination.path))
            #expect(try Data(contentsOf: destination) == Data("file-contents".utf8))
        }

        @Test
        func `the scoped download deletes the staged file after the closure`() async throws {

            let source = try Self.stagedFile(contents: "payload")
            let session = MockNetworkSession()
            session.enqueueDownload(Response(
                statusCode: .ok,
                headers: Headers(),
                content: source
            ))

            let existedDuring = try await SessionClient(session).download(Endpoint()) { url in
                FileManager.default.fileExists(atPath: url.path)
            }

            #expect(existedDuring)
            #expect(!FileManager.default.fileExists(atPath: source.path))
        }

        @Test
        func `downloadTask delivers the file at the destination`() async throws {

            let source = try Self.stagedFile(contents: "contents")
            let destination = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
            defer { try? FileManager.default.removeItem(at: destination) }

            let session = MockNetworkSession()
            session.enqueueDownload(Response(
                statusCode: .ok,
                headers: Headers(),
                content: source
            ))

            let operation = SessionClient(session).downloadTask(
                Endpoint(),
                to: destination
            )
            let response = try await operation.value

            #expect(response.content == destination)
            #expect(FileManager.default.fileExists(atPath: destination.path))
        }

        @Test
        func `a non-success download body is decoded into the typed error and the file is removed`() async throws {

            let staged = try Self.stagedFile(contents: #"{"code":"invalid","message":"bad"}"#)
            let destination = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
            defer { try? FileManager.default.removeItem(at: destination) }

            let session = MockNetworkSession()
            session.enqueueDownload(Response(
                statusCode: .badRequest,
                headers: Headers(),
                content: staged
            ))
            let client = SessionClient(session).decodingError(APIError.self)

            let error = await #expect(throws: SwiftNetworkingError.self) {
                try await client.download(
                    Endpoint(),
                    to: destination
                )
            }

            guard case let .server(statusCode, underlying) = error else {
                Issue.record("expected .server, got \(String(describing: error))")
                return
            }
            #expect(statusCode == .badRequest)
            #expect(underlying as? APIError == APIError(code: "invalid", message: "bad"))
            #expect(!FileManager.default.fileExists(atPath: staged.path))
        }

        @Test
        func `a download carrying an upload body throws`() async {

            let session = MockNetworkSession()
            session.enqueueDownload(Self.fileResponse())

            await #expect(throws: SwiftNetworkingError.self) {
                try await SessionClient(session).download(
                    Endpoint().method(.post).upload(Data("payload".utf8)),
                    to: URL(fileURLWithPath: "/tmp/never.bin")
                )
            }
            #expect(session.capturedDownloads.isEmpty)
        }

        @Test
        func `downloadTask cancelProducingResumeData surfaces resume data`() async throws {

            let session = MockNetworkSession()
            let resumeData = Data("resume".utf8)
            session.enqueueDownload(
                Self.fileResponse(),
                resumeData: resumeData
            )
            session.holdDownloadUntilCancel()
            let operation = SessionClient(session)
                .downloadTask(
                    Endpoint(),
                    to: URL(fileURLWithPath: "/tmp/never.bin")
                )

            for await status in operation.status where status == .running {
                break
            }

            let produced = await operation.cancelProducingResumeData()

            #expect(produced == resumeData)
        }

        @Test
        func `render error surfaces via value`() async {

            let session = MockNetworkSession()
            session.enqueueDownload(Self.fileResponse())

            let operation = SessionClient(session)
                .downloadTask(
                    Endpoint().method(.post).body(AlwaysFailsEncoding()),
                    to: URL(fileURLWithPath: "/tmp/never.bin")
                )

            await #expect(throws: SwiftNetworkingError.self) {
                try await operation.value
            }
        }

    }
}

// MARK: - Always fails encoding
extension `Client layer`.Download {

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

// MARK: - API error
extension `Client layer`.Download {

    private struct APIError: Error, Codable, Equatable {

        // MARK: Properties
        let code: String
        let message: String
    }
}
