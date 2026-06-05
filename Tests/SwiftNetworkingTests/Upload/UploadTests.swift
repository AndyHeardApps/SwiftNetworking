import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct `Upload layer` {

    // MARK: - Helpers
    static func payload(_ count: Int) -> Data {
        Data((0..<count).map { UInt8($0 % 256) })
    }

    static func etagResponse(_ etag: String) -> Response<Data> {
        Response(
            statusCode: .ok,
            headers: [.etag: etag],
            content: Data()
        )
    }

    static func contentRange(_ request: PreparedRequest) -> String? {
        request.headers?.values(forKey: .contentRange)?.values.first
    }

    static func uploadedData(_ body: UploadBody) -> Data? {

        guard case let .data(data) = body else {
            return nil
        }

        return data
    }
}
