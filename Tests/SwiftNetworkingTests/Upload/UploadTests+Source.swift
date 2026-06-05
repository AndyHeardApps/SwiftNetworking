import Foundation
import Testing
@testable import SwiftNetworking

extension `Upload layer` {

    @Suite
    struct Source {

        @Test
        func `a file source streams the same slices as the equivalent data source`() async throws {

            let payload = `Upload layer`.payload(10)
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
            try payload.write(to: url)
            defer { try? FileManager.default.removeItem(at: url) }

            let session = MockNetworkSession()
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

            let _ = try await uploader.upload(.file(url))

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
