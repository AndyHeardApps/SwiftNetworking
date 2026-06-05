import Foundation
import Testing
@testable import SwiftNetworking

extension BodyPipeline {

    @Suite
    struct ModifiedBody {

        @Test
        func `modified body description`() {

            let body = SwiftNetworking.ModifiedBody(content: PlainBody(), modifier: UppercaseModifier())
            #expect(body.description.contains("ModifiedBody"))
        }

        @Test
        func `single modifier transforms body data`() throws {

            let body = PlainBody().modifier(UppercaseModifier())

            let data = try #require(try body.body())

            #expect(String(decoding: data, as: UTF8.self) == "HELLO")
        }

        @Test
        func `single modifier with content type override propagates new type`() {

            let body = PlainBody().modifier(OverrideContentTypeModifier(ContentType("application/custom")))

            #expect(body.contentType.rawValue == "application/custom")
        }

        @Test
        func `single modifier with default modifyContentType passes type through`() {

            let body = PlainBody().modifier(UppercaseModifier())

            #expect(body.contentType.rawValue == PlainBody().contentType.rawValue)
        }

        @Test
        func `two modifiers chain in order innermost first`() throws {

            let body = PlainBody()
                .modifier(UppercaseModifier())
                .modifier(SuffixModifier("!"))

            let data = try #require(try body.body())

            #expect(String(decoding: data, as: UTF8.self) == "HELLO!")
        }

        @Test
        func `second modifier content type override wins`() {

            let body = PlainBody()
                .modifier(OverrideContentTypeModifier(ContentType("application/first")))
                .modifier(OverrideContentTypeModifier(ContentType("application/second")))

            #expect(body.contentType.rawValue == "application/second")
        }

        @Test
        func `nil body passes through modifier chain`() throws {

            let body = NilBody().modifier(UppercaseModifier())

            let data = try body.body()

            #expect(data == nil)
        }

        @Test
        func `error thrown by modifier propagates`() {

            let body = PlainBody().modifier(ThrowingModifier())

            #expect {
                try body.body()
            } throws: { error in
                guard case SwiftNetworkingError.unknown = error else {
                    return false
                }

                return true
            }
        }
    }
}
