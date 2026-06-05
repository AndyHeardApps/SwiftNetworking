import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Base URL` {

        @Test
        func `components`() {

            let url = BaseURL(
                scheme: "https",
                host: "example.com"
            )

            #expect(url.scheme == "https")
            #expect(url.host == "example.com")
            #expect(url.port == nil)
            #expect(url.path == nil)
        }

        @Test
        func `with port`() {

            let url = BaseURL(
                scheme: "https",
                host: "example.com",
                port: 8080
            )

            #expect(url.port == 8080)
        }

        @Test
        func `with path`() {

            let url = BaseURL(
                scheme: "https",
                host: "example.com",
                path: "v1"
            )

            #expect(url.path?.pathComponents == ["v1"])
        }

        @Test
        func `equality`() {

            let a = BaseURL(
                scheme: "https",
                host: "example.com"
            )
            let b = BaseURL(
                scheme: "https",
                host: "example.com"
            )

            #expect(a == b)
        }

        @Test
        func `description contains scheme and host`() {

            let url = BaseURL(
                scheme: "https",
                host: "example.com"
            )

            #expect(url.description.contains("https"))
            #expect(url.description.contains("example.com"))
        }

        @Test
        func `description url format`() {

            let url = BaseURL(
                scheme: "https",
                host: "example.com"
            )

            #expect(url == #url("https://example.com"))
        }

        @Test
        func `description with port`() {

            let url = BaseURL(
                scheme: "https",
                host: "example.com",
                port: 8080
            )

            #expect(url == #url("https://example.com:8080"))
        }

        @Test
        func `description with path`() {

            let url = BaseURL(
                scheme: "https",
                host: "example.com",
                path: "v1"
            )

            #expect(url == #url("https://example.com/v1"))
        }
    }
}
