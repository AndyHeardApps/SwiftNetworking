import Foundation
import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct Authorizing {

        @Test
        func `bearer header value`() {

            let auth = Authorization.bearer(token: "abc123")

            #expect(auth.headerValue == "Bearer abc123")
        }

        @Test
        func `basic header value`() {

            let auth = Authorization.basic(username: "user", password: "pass")
            let expected = "Basic " + Data("user:pass".utf8).base64EncodedString()

            #expect(auth.headerValue == expected)
        }

        @Test
        func `custom header value`() {

            let auth = Authorization.custom("Token xyz")

            #expect(auth.headerValue == "Token xyz")
        }

        @Test
        func `bearer description redacts the token`() {

            let auth = Authorization.bearer(token: "abc123")

            #expect(auth.description == "Bearer <redacted>")
            #expect(!auth.description.contains("abc123"))
        }

        @Test
        func `basic description redacts password`() {

            let auth = Authorization.basic(username: "user", password: "pass")

            #expect(auth.description.contains("user"))
            #expect(!auth.description.contains("pass"))
            #expect(auth.description.contains("<redacted>"))
        }

        @Test
        func `custom description redacts the value`() {

            let auth = Authorization.custom("Token xyz789")

            #expect(auth.description == "Custom: <redacted>")
            #expect(!auth.description.contains("xyz789"))
        }
    }
}
