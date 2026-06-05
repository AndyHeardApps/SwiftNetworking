import Foundation
import Testing
@testable import SwiftNetworking

extension `Upload layer` {

    @Suite
    struct RangedPut {

        @Test
        func `splits the source into contiguous ranged PUT parts covering the whole body`() async throws {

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
            #expect(session.capturedRequests.allSatisfy { $0.method == .put })
            #expect(result.receipts.map(\.etag) == ["etag-0", "etag-1", "etag-2", "etag-3"])
            #expect(result.finalResponse == nil)
        }

        @Test
        func `each part carries the matching byte slice`() async throws {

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

            let _ = try await uploader.upload(.data(payload))

            let slices = session.capturedUploads.compactMap(`Upload layer`.uploadedData)
            #expect(
                slices == [
                    payload.subdata(in: 0..<3),
                    payload.subdata(in: 3..<6),
                    payload.subdata(in: 6..<9),
                    payload.subdata(in: 9..<10)
                ]
            )
        }
    }
}
