import Foundation
import Testing
@testable import SwiftNetworking

extension `Upload layer` {

    @Suite
    struct Progress {

        @Test
        func `progress accumulates bytes and ends at the total`() async throws {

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

            let progress = uploader.progress
            let _ = try await uploader.upload(.data(payload))

            var samples: [Int64] = []
            for await snapshot in progress {
                samples.append(snapshot.bytesSent)
            }

            #expect(samples == [3, 6, 9, 10])
        }
    }
}
