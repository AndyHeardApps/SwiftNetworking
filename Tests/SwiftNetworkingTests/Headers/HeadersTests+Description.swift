import Foundation
import Testing
@testable import SwiftNetworking

extension HeaderFields {

    @Suite
    struct `Description and representation` {

        @Test
        func `headers description`() {

            let headers: Headers = [.accept: "application/json"]

            #expect(headers.description.contains("Accept"))
            #expect(headers.description.contains("application/json"))
        }

        @Test
        func `joins values with comma`() {

            var headers = Headers()
            headers.append(
                key: .accept,
                value: "application/json"
            )
            headers.append(
                key: .accept,
                value: "text/plain"
            )
            let header = headers.values(forKey: .accept)!

            #expect(header.description == "Accept: application/json, text/plain")
        }

        @Test
        func `dictionary representation`() throws {

            let dict: [Headers.Key: any CustomStringConvertible] = [.accept: "application/json"]

            try assertRequest {
                Endpoint().headers(dict)
            } expected: {
                $0.headers = [.accept: "application/json"]
            }
        }

        @Test
        func `array tuple representation`() throws {

            let arr: [(Headers.Key, any CustomStringConvertible)] = [(.accept, "application/json")]

            try assertRequest {
                Endpoint().headers(arr)
            } expected: {
                $0.headers = [.accept: "application/json"]
            }
        }
    }
}
