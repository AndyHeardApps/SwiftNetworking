import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct BodyPipeline {
}

// MARK: - Plain body
extension BodyPipeline {

    struct PlainBody: BodyContent {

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
extension BodyPipeline {

    struct NilBody: BodyContent {

        // MARK: Properties
        var contentType: ContentType {
            .textPlain
        }

        // MARK: Functions
        func body() throws(SwiftNetworkingError) -> Data? {
            nil
        }
    }
}

// MARK: - Uppercase modifier
extension BodyPipeline {

    struct UppercaseModifier: BodyModifier {

        // MARK: Functions
        func modify(body: Data?) throws(SwiftNetworkingError) -> Data? {

            guard let body else {
                return nil
            }

            return String(
                decoding: body,
                as: UTF8.self
            )
            .uppercased()
            .data(using: .utf8)
        }
    }
}

// MARK: - Suffix modifier
extension BodyPipeline {

    struct SuffixModifier: BodyModifier {

        // MARK: Properties
        let suffix: String

        // MARK: Initializer
        init(_ suffix: String) {
            self.suffix = suffix
        }

        // MARK: Functions
        func modify(body: Data?) throws(SwiftNetworkingError) -> Data? {

            guard let body else {
                return nil
            }

            return (String(
                decoding: body,
                as: UTF8.self
            ) + suffix).data(using: .utf8)
        }
    }
}

// MARK: - Override content type modifier
extension BodyPipeline {

    struct OverrideContentTypeModifier: BodyModifier {

        // MARK: Properties
        let newType: ContentType

        // MARK: Initializer
        init(_ newType: ContentType) {
            self.newType = newType
        }

        // MARK: Functions
        func modify(body: Data?) throws(SwiftNetworkingError) -> Data? {
            body
        }

        func modifyContentType(_ contentType: ContentType) -> ContentType {
            newType
        }
    }
}

// MARK: - Throwing modifier
extension BodyPipeline {

    struct ThrowingModifier: BodyModifier {

        // MARK: Functions
        func modify(body: Data?) throws(SwiftNetworkingError) -> Data? {

            throw .unknown(URLError(.badURL))
        }
    }
}
