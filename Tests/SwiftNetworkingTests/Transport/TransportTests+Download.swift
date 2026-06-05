import Foundation
import Testing
@testable import SwiftNetworking

extension `Transport layer` {

    @Suite
    struct Download {

        // MARK: - Helpers
        private static func fileResponse(
            url: URL = URL(fileURLWithPath: "/tmp/download.bin")
        ) -> Response<URL> {
            Response(
                statusCode: .ok,
                headers: Headers(),
                content: url
            )
        }

        @Test
        func `initial status is created`() {

            let task = MockDownloadNetworkTask(result: .success(Self.fileResponse()))

            #expect(task.currentStatus == .created)
        }

        @Test
        func `successful response transitions to completed`() async throws {

            let task = MockDownloadNetworkTask(result: .success(Self.fileResponse()))
            task.resume()
            _ = try await task.response()

            #expect(task.currentStatus == .completed)
        }

        @Test
        func `failed response transitions to failed`() async {

            let task = MockDownloadNetworkTask(result: .failure(.transport(URLError(.timedOut))))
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

            let task = MockDownloadNetworkTask(result: .success(Self.fileResponse()))
            task.cancel()

            await #expect(throws: SwiftNetworkingError.self) {
                try await task.response()
            }
        }

        @Test
        func `status stream emits transitions in order`() async throws {

            let task = MockDownloadNetworkTask(result: .success(Self.fileResponse()))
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
        func `download reaches response and maps the file URL`() async throws {

            let session = MockNetworkSession()
            let fileURL = URL(fileURLWithPath: "/tmp/payload.zip")
            session.enqueueDownload(Response(
                statusCode: .ok,
                headers: Headers(),
                content: fileURL
            ))
            let request = PreparedRequest(url: BaseURL(
                scheme: "https",
                host: "api.example.com"
            ))

            let task = session.downloadTask(for: request)
            task.resume()
            let response = try await task.response()

            #expect(response.statusCode == .ok)
            #expect(response.content == fileURL)
        }

        @Test
        func `cancelProducingResumeData returns the enqueued data`() async throws {

            let session = MockNetworkSession()
            let resumeData = Data("resume".utf8)
            session.enqueueDownload(
                Self.fileResponse(),
                resumeData: resumeData
            )
            let request = PreparedRequest(url: BaseURL(
                scheme: "https",
                host: "api.example.com"
            ))

            let task = session.downloadTask(for: request)
            task.resume()
            let produced = await task.cancelProducingResumeData()

            #expect(produced == resumeData)
        }

        @Test
        func `downloadTask resumingFrom routes through the session and reaches response`() async throws {

            let session = MockNetworkSession()
            let fileURL = URL(fileURLWithPath: "/tmp/resumed.zip")
            session.enqueueDownload(Response(
                statusCode: .ok,
                headers: Headers(),
                content: fileURL
            ))
            let resumeData = Data("resume-token".utf8)

            let task = session.downloadTask(resumingFrom: resumeData)
            task.resume()
            let response = try await task.response()

            #expect(session.capturedResumes == [resumeData])
            #expect(response.content == fileURL)
        }
    }
}
