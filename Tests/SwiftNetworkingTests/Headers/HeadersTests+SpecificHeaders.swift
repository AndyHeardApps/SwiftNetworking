import Testing
@testable import SwiftNetworking

extension HeaderFields {

    @Suite
    struct `Specific headers` {

        @Test
        func `set content type mutating`() {

            var headers = Headers()
            headers.setContentType(.json)

            let value = headers.values(forKey: .contentType)?.values.first
            #expect(value?.contains("application/json") == true)
        }

        @Test
        func `content type non mutating`() {

            let headers = Headers()
            let updated = headers.contentType(.json)

            #expect(headers.values(forKey: .contentType) == nil)
            let value = updated.values(forKey: .contentType)?.values.first
            #expect(value?.contains("application/json") == true)
        }

        @Test
        func `set accept mutating`() {

            var headers = Headers()
            headers.setAccept(.json)

            let value = headers.values(forKey: .accept)?.values.first
            #expect(value?.contains("application/json") == true)
        }

        @Test
        func `accept non mutating`() {

            let headers = Headers()
            let updated = headers.accept(.json)

            #expect(headers.values(forKey: .accept) == nil)
            let value = updated.values(forKey: .accept)?.values.first
            #expect(value?.contains("application/json") == true)
        }

        @Test
        func `set authorization mutating`() {

            var headers = Headers()
            headers.setAuthorization(.bearer(token: "abc123"))

            #expect(headers.values(forKey: .authorization)?.values == ["Bearer abc123"])
        }

        @Test
        func `authorization non mutating`() {

            let headers = Headers()
            let updated = headers.authorization(.bearer(token: "abc123"))

            #expect(headers.values(forKey: .authorization) == nil)
            #expect(updated.values(forKey: .authorization)?.values == ["Bearer abc123"])
        }

        @Test
        func `cache control helper`() {

            let headers = Headers().cacheControl(.maxAge(60))

            #expect(headers.values(forKey: .cacheControl)?.values == ["max-age=60"])
        }

        @Test
        func `set cache control mutating`() {

            var headers = Headers()
            headers.setCacheControl(.noCache)

            #expect(headers.values(forKey: .cacheControl)?.values == ["no-cache"])
        }

        @Test
        func `accept language helper`() {

            let headers = Headers().acceptLanguage(.english)

            let value = headers.values(forKey: .acceptLanguage)?.values.first
            #expect(value?.contains("en") == true)
        }

        @Test
        func `set accept language mutating`() {

            var headers = Headers()
            headers.setAcceptLanguage(.english)

            let value = headers.values(forKey: .acceptLanguage)?.values.first
            #expect(value?.contains("en") == true)
        }

        @Test
        func `set content encoding mutating`() {

            var headers = Headers()
            headers.setContentEncoding(.gzip)

            let value = headers.values(forKey: .contentEncoding)?.values.first
            #expect(value?.contains("gzip") == true)
        }

        @Test
        func `content encoding non mutating`() {

            let headers = Headers()
            let updated = headers.contentEncoding(.gzip)

            #expect(headers.values(forKey: .contentEncoding) == nil)
            let value = updated.values(forKey: .contentEncoding)?.values.first
            #expect(value?.contains("gzip") == true)
        }

        @Test
        func `set accept encoding mutating`() {

            var headers = Headers()
            headers.setAcceptEncoding(.br)

            let value = headers.values(forKey: .acceptEncoding)?.values.first
            #expect(value?.contains("br") == true)
        }

        @Test
        func `accept encoding non mutating`() {

            let headers = Headers()
            let updated = headers.acceptEncoding(.deflate)

            #expect(headers.values(forKey: .acceptEncoding) == nil)
            let value = updated.values(forKey: .acceptEncoding)?.values.first
            #expect(value?.contains("deflate") == true)
        }

        @Test
        func `set content language mutating`() {

            var headers = Headers()
            headers.setContentLanguage(.english)

            let value = headers.values(forKey: .contentLanguage)?.values.first
            #expect(value?.contains("en") == true)
        }

        @Test
        func `content language non mutating`() {

            let headers = Headers()
            let updated = headers.contentLanguage(.english)

            #expect(headers.values(forKey: .contentLanguage) == nil)
            let value = updated.values(forKey: .contentLanguage)?.values.first
            #expect(value?.contains("en") == true)
        }

        @Test
        func `set connection mutating`() {

            var headers = Headers()
            headers.setConnection(.close)

            #expect(headers.values(forKey: .connection)?.values == ["close"])
        }

        @Test
        func `connection helper`() {

            let headers = Headers().connection(.keepAlive)

            #expect(headers.values(forKey: .connection)?.values == ["keepAlive"])
        }
    }
}
