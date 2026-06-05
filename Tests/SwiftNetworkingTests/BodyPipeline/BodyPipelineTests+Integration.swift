import Foundation
import Testing
@testable import SwiftNetworking

extension BodyPipeline {

    @Suite
    struct Integration {

        @Test
        func `modifier transforms body data in request`() throws {

            try assertRequest {
                Endpoint().body(PlainBody().modifier(UppercaseModifier()))
            } expected: {
                $0.headers = [.contentType: "text/plain"]
                $0.body = .string("HELLO")
            }
        }

        @Test
        func `modifier updates content type header in request`() throws {

            try assertRequest {
                Endpoint().body(
                    PlainBody().modifier(OverrideContentTypeModifier(ContentType("application/custom")))
                )
            } expected: {
                $0.headers = [.contentType: "application/custom"]
                $0.body = .string("hello")
            }
        }
    }
}
