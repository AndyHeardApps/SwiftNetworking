import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct Body {
}

// MARK: - Item
extension Body {

    struct Item: Codable, Equatable {

        // MARK: Properties
        let id: Int
        let name: String
    }
}

// MARK: - Camel case item
extension Body {

    struct CamelCaseItem: Encodable {

        // MARK: Properties
        let camelCaseProperty: String
    }
}

// MARK: - Always fails encoding
extension Body {

    struct AlwaysFailsEncoding: Encodable {

        // MARK: Functions
        func encode(to encoder: any Encoder) throws {

            throw EncodingError.invalidValue(
                "",
                .init(
                    codingPath: [],
                    debugDescription: "intentional"
                )
            )
        }
    }
}

// MARK: - Plain text body
extension Body {

    struct PlainTextBody: BodyContent {

        // MARK: Properties
        var contentType: ContentType {
            .textPlain
        }

        // MARK: Functions
        func body() throws(SwiftNetworkingError) -> Data? {
            "hello".data(using: .utf8)
        }
    }
}

// MARK: - Nil body
extension Body {

    struct NilBody: BodyContent {

        // MARK: Properties
        var contentType: ContentType {
            .json
        }

        // MARK: Functions
        func body() throws(SwiftNetworkingError) -> Data? {
            nil
        }
    }
}
