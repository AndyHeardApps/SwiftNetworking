import Foundation
import Testing
@testable import SwiftNetworking

extension `Upload layer` {

    @Suite
    struct Finalize {

        @Test
        func `a finalizing strategy issues a closing request after every part`() async throws {

            let session = MockNetworkSession()
            let payload = `Upload layer`.payload(10)
            for index in 0..<4 {
                session.enqueue(`Upload layer`.etagResponse("etag-\(index)"))
            }
            session.enqueue(
                Response(
                    statusCode: .created,
                    headers: Headers(),
                    content: Data()
                )
            )
            let uploader = ResumableUploader(
                client: SessionClient(session),
                strategy: FinalizingStrategy(),
                configuration: ChunkedUploadConfiguration(
                    chunkSize: 3,
                    maxConcurrentParts: 1
                )
            )

            let result = try await uploader.upload(.data(payload))

            #expect(session.capturedRequests.count == 5)
            #expect(result.receipts.count == 4)
            #expect(result.finalResponse?.statusCode == .created)
        }
    }
}

// MARK: - Fixtures
extension `Upload layer`.Finalize {

    private struct FinalizingStrategy: ResumableUploadStrategy {

        // MARK: Resumable upload strategy
        func part(for chunk: UploadChunk) -> some Request<Data> {
            Endpoint()
                .method(.put)
                .upload(chunk.data)
        }

        func finalize(_ receipts: [UploadPartReceipt]) -> Endpoint? {
            Endpoint()
        }
    }
}
