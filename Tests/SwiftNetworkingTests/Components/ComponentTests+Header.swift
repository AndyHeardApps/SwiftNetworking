import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct Header {

        @Test
        func `key static members`() {

            #expect(Headers.Key.userAgent.rawValue == "User-Agent")
            #expect(Headers.Key.contentLength.rawValue == "Content-Length")
            #expect(Headers.Key.cacheControl.rawValue == "Cache-Control")
            #expect(Headers.Key.ifModifiedSince.rawValue == "If-Modified-Since")
            #expect(Headers.Key.lastModified.rawValue == "Last-Modified")
            #expect(Headers.Key.etag.rawValue == "Etag")
            #expect(Headers.Key.ifNoneMatch.rawValue == "If-None-Match")
            #expect(Headers.Key.location.rawValue == "Location")
            #expect(Headers.Key.xRequestedWith.rawValue == "X-Requested-With")
            #expect(Headers.Key.acceptEncoding.rawValue == "Accept-Encoding")
            #expect(Headers.Key.contentEncoding.rawValue == "Content-Encoding")
            #expect(Headers.Key.acceptLanguage.rawValue == "Accept-Language")
            #expect(Headers.Key.contentLanguage.rawValue == "Content-Language")
            #expect(Headers.Key.connection.rawValue == "Connection")
        }

        @Test
        func `key description is raw value`() {

            let key = Headers.Key.contentType

            #expect(key.description == key.rawValue)
        }

        @Test
        func `description single value`() {

            let header = Headers.Header(
                key: .accept,
                value: "application/json"
            )

            #expect(header.description == "Accept: application/json")
        }

        @Test
        func `description multiple values`() {

            let header = Headers.Header(
                key: .accept,
                values: ["application/json", "text/plain"]
            )

            #expect(header.description == "Accept: application/json, text/plain")
        }
    }
}
