import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct `Client layer` {

    // MARK: - Helpers
    static func okResponse(body: Data = Data()) -> Response<Data> {
        Response(
            statusCode: .ok,
            headers: Headers(),
            content: body
        )
    }

    static func response(statusCode: StatusCode) -> Response<Data> {
        Response(
            statusCode: statusCode,
            headers: Headers(),
            content: Data()
        )
    }
}
