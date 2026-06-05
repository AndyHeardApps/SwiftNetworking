import Foundation
import Testing
@testable import SwiftNetworking

extension `Upload layer` {

    @Suite
    struct Errors {

        @Test
        func `a failing part propagates the error`() async {

            let session = MockNetworkSession()
            let payload = `Upload layer`.payload(10)
            session.enqueue(.failure(.transport(URLError(.timedOut))))
            let uploader = ResumableUploader(
                client: SessionClient(session),
                strategy: RangedPutUploadStrategy(),
                configuration: ChunkedUploadConfiguration(
                    chunkSize: 3,
                    maxConcurrentParts: 1
                )
            )

            await #expect(throws: SwiftNetworkingError.self) {
                let _ = try await uploader.upload(.data(payload))
            }
        }
    }
}
