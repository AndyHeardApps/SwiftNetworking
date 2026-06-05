import Foundation
import Testing
@testable import SwiftNetworking

extension `Upload layer` {

    @Suite
    struct Resume {

        @Test
        func `supplied receipts skip their parts and complete the set`() async throws {

            let session = MockNetworkSession()
            let payload = `Upload layer`.payload(10)
            session.enqueue(`Upload layer`.etagResponse("etag-1"))
            session.enqueue(`Upload layer`.etagResponse("etag-3"))
            let uploader = ResumableUploader(
                client: SessionClient(session),
                strategy: RangedPutUploadStrategy(),
                configuration: ChunkedUploadConfiguration(
                    chunkSize: 3,
                    maxConcurrentParts: 1
                )
            )

            let result = try await uploader.upload(
                .data(payload),
                resuming: [
                    UploadPartReceipt(index: 0, etag: "old-0"),
                    UploadPartReceipt(index: 2, etag: "old-2")
                ]
            )

            let ranges = session.capturedRequests.compactMap(`Upload layer`.contentRange)
            #expect(ranges == ["bytes 3-5/10", "bytes 9-9/10"])
            #expect(result.receipts.map(\.index) == [0, 1, 2, 3])
            #expect(result.receipts.map(\.etag) == ["old-0", "etag-1", "old-2", "etag-3"])
        }

        @Test
        func `a strategy probe skips already-uploaded parts`() async throws {

            let session = MockNetworkSession()
            let payload = `Upload layer`.payload(10)
            session.enqueue(`Upload layer`.etagResponse("etag-1"))
            session.enqueue(`Upload layer`.etagResponse("etag-2"))
            session.enqueue(`Upload layer`.etagResponse("etag-3"))
            let uploader = ResumableUploader(
                client: SessionClient(session),
                strategy: ProbingStrategy(probed: [UploadPartReceipt(index: 0, etag: "probed-0")]),
                configuration: ChunkedUploadConfiguration(
                    chunkSize: 3,
                    maxConcurrentParts: 1
                )
            )

            let result = try await uploader.upload(.data(payload))

            #expect(session.capturedRequests.count == 3)
            #expect(result.receipts.map(\.index) == [0, 1, 2, 3])
            #expect(result.receipts.first?.etag == "probed-0")
        }
    }
}

// MARK: - Fixtures
extension `Upload layer`.Resume {

    private struct ProbingStrategy: ResumableUploadStrategy {

        // MARK: Properties
        let probed: [UploadPartReceipt]

        // MARK: Resumable upload strategy
        func existingReceipts() async throws(SwiftNetworkingError) -> [UploadPartReceipt] {
            probed
        }

        func part(for chunk: UploadChunk) -> some Request<Data> {

            let range = "bytes \(chunk.range.lowerBound)-\(chunk.range.upperBound - 1)/\(chunk.totalSize)"

            return Endpoint()
                .method(.put)
                .headers([.contentRange: range])
                .upload(chunk.data)
        }
    }
}
