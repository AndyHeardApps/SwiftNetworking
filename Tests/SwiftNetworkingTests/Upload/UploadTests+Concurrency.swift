import Foundation
import Testing
@testable import SwiftNetworking

extension `Upload layer` {

    @Suite
    struct Concurrency {

        @Test
        func `sequential uploads send parts in index order`() async throws {

            let session = MockNetworkSession()
            let payload = `Upload layer`.payload(10)
            for index in 0..<4 {
                session.enqueue(`Upload layer`.etagResponse("etag-\(index)"))
            }
            let uploader = ResumableUploader(
                client: SessionClient(session),
                strategy: RangedPutUploadStrategy(),
                configuration: ChunkedUploadConfiguration(
                    chunkSize: 3,
                    maxConcurrentParts: 1
                )
            )

            let result = try await uploader.upload(.data(payload))

            let ranges = session.capturedRequests.compactMap(`Upload layer`.contentRange)
            #expect(
                ranges == [
                    "bytes 0-2/10",
                    "bytes 3-5/10",
                    "bytes 6-8/10",
                    "bytes 9-9/10"
                ]
            )
            #expect(result.receipts.map(\.index) == [0, 1, 2, 3])
        }

        @Test
        func `parallel uploads cover every chunk exactly once`() async throws {

            let session = MockNetworkSession()
            let payload = `Upload layer`.payload(10)
            for index in 0..<4 {
                session.enqueue(`Upload layer`.etagResponse("etag-\(index)"))
            }
            let uploader = ResumableUploader(
                client: SessionClient(session),
                strategy: RangedPutUploadStrategy(),
                configuration: ChunkedUploadConfiguration(
                    chunkSize: 3,
                    maxConcurrentParts: 4
                )
            )

            let result = try await uploader.upload(.data(payload))

            let ranges = Set(session.capturedRequests.compactMap(`Upload layer`.contentRange))
            #expect(
                ranges == [
                    "bytes 0-2/10",
                    "bytes 3-5/10",
                    "bytes 6-8/10",
                    "bytes 9-9/10"
                ]
            )
            #expect(result.receipts.map(\.index) == [0, 1, 2, 3])
            #expect(session.capturedRequests.count == 4)
        }
    }
}
