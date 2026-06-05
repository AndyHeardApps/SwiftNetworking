import MacroTesting
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import Testing
@testable import SwiftNetworkingMacros

@Suite(
  .macros(
    ["url": URLMacro.self],
    record: .missing
  )
)
struct `URLMacro Tests` {}

// MARK: - Tests
extension `URLMacro Tests` {
    
    @Test
    func `basic expansion`() {

        assertMacro {
            """
            let url = #url("https://www.example.com")
            """
        } expansion: {
            """
            let url = BaseURL(scheme: "https", host: "www.example.com")
            """
        }
    }
    
    @Test
    func `missing scheme`() {

        assertMacro {
            """
            let url = #url("www.example.com")
            """
        } diagnostics: {
            """
            let url = #url("www.example.com")
                      ┬──────────────────────
                      ╰─ 🛑 No scheme found in URL. Explicitly specify the scheme of your URL such as 'https://'.
            """
        }
    }
    
    @Test
    func `invalid parameter`() {

        assertMacro {
            """
            let url = #url(123)
            """
        } diagnostics: {
            """
            let url = #url(123)
                      ┬────────
                      ╰─ 🛑 '#url' only accepts a `StringLiteral` parameter.
            """
        }
    }

    @Test
    func `with path`() {

        assertMacro {
            """
            let url = #url("http://www.example.com/path1/path2")
            """
        } expansion: {
            """
            let url = BaseURL(scheme: "http", host: "www.example.com", path: "/path1/path2")
            """
        }
    }

    @Test
    func `with port`() {

        assertMacro {
            """
            let url = #url("http://www.example.com:80")
            """
        } expansion: {
            """
            let url = BaseURL(scheme: "http", host: "www.example.com", port: 80)
            """
        }
    }
    
    @Test
    func `with path and port`() {

        assertMacro {
            """
            let url = #url("http://www.example.com:80/path1/path2")
            """
        } expansion: {
            """
            let url = BaseURL(scheme: "http", host: "www.example.com", port: 80, path: "/path1/path2")
            """
        }
    }
    
    @Test
    func `with query`() {

        assertMacro {
            """
            let url = #url("http://www.example.com:80/path1/path2?a&b=c")
            """
        } diagnostics: {
          """
          let url = #url("http://www.example.com:80/path1/path2?a&b=c")
                    ┬    ─────────────────────────────────────────────
                    ╰─ ⚠️ Query detected in URL. This will be ignored.
          """
        } expansion: {
          """
          let url = BaseURL(scheme: "http", host: "www.example.com", port: 80, path: "/path1/path2")
          """
        }
    }
    
    @Test
    func `with IP address`() {

        assertMacro {
            """
            let url = #url("http://192.168.0.1:80")
            """
        } expansion: {
          """
          let url = BaseURL(scheme: "http", host: "192.168.0.1", port: 80)
          """
        }
    }
    
    @Test
    func `with localhost`() {

        assertMacro {
            """
            let url = #url("http://localhost:80")
            """
        } expansion: {
          """
          let url = BaseURL(scheme: "http", host: "localhost", port: 80)
          """
        }
    }
}
