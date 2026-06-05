import Foundation
import Testing
@testable import SwiftNetworking

extension Body.Integration {

    @Suite
    struct BodyModification {

        @Test
        func `last body wins`() throws {

            var expectedHeaders = Headers()
            expectedHeaders.append(
                key: .contentType,
                value: "application/json"
            )
            expectedHeaders.append(
                key: .contentType,
                value: "application/json"
            )

            try assertRequest {
                Endpoint()
                    .body(["first": 1] as [String: Any])
                    .body(["second": 2] as [String: Any])
            } expected: {
                $0.headers = expectedHeaders
                $0.body = .jsonObject { dict in
                    #expect(dict["second"] as? Int == 2)
                    #expect(dict["first"] == nil)
                }
            }
        }

        @Test
        func `custom body content sets correct content type and body`() throws {

            try assertRequest {
                Endpoint().body(Body.PlainTextBody())
            } expected: {
                $0.headers = [.contentType: "text/plain"]
                $0.body = .string("hello")
            }
        }

        @Test
        func `nil body content produces nil body with content type`() throws {

            try assertRequest {
                Endpoint().body(Body.NilBody())
            } expected: {
                $0.headers = [.contentType: "application/json"]
                $0.body = .none
            }
        }

        // MARK: - Closure-style body overloads

        @Test
        func `closure body content overload`() throws {

            try assertRequest {
                Endpoint().body { Body.PlainTextBody() }
            } expected: {
                $0.headers = [.contentType: "text/plain"]
                $0.body = .string("hello")
            }
        }

        @Test
        func `closure encodable overload`() throws {

            try assertRequest {
                Endpoint().body { Body.Item(id: 1, name: "widget") }
            } expected: {
                $0.headers = [.contentType: "application/json"]
                $0.body = .jsonObject { dict in
                    #expect(dict["id"] as? Int == 1)
                }
            }
        }

        @Test
        func `closure dictionary overload`() throws {

            try assertRequest {
                Endpoint().body { ["answer": 42] as [String: Any] }
            } expected: {
                $0.headers = [.contentType: "application/json"]
                $0.body = .jsonObject { dict in
                    #expect(dict["answer"] as? Int == 42)
                }
            }
        }

        @Test
        func `closure array overload sets json content type`() throws {

            let result = try build(Endpoint().body { [1, 2, 3] as [Any] })

            #expect(result.headers?.values(forKey: .contentType)?.values.first == "application/json")
        }

        @Test
        func `form url encoded body sets correct content type`() throws {

            let query = Query([Query.Item.string(key: "grant_type", value: "client_credentials")])
            let formURLEncoded = FormURLEncoded(query)

            let result = try build(Endpoint().body(formURLEncoded))

            #expect(
                result.headers?.values(forKey: .contentType)?.values.first
                    == "application/x-www-form-urlencoded"
            )
        }
    }
}
