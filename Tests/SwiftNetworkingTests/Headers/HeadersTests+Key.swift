import Testing
@testable import SwiftNetworking

extension HeaderFields {

    @Suite
    struct Key {

        @Test
        func `capitalization`() {

            let key = Headers.Key("content-type")

            #expect(key.rawValue == "Content-Type")
        }

        @Test
        func `static members are capitalized`() {

            #expect(Headers.Key.contentType.rawValue == "Content-Type")
            #expect(Headers.Key.authorization.rawValue == "Authorization")
            #expect(Headers.Key.accept.rawValue == "Accept")
        }
    }
}
