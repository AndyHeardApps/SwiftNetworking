import Testing
@testable import SwiftNetworking

extension HeaderFields {

    @Suite
    struct Lookup {

        @Test
        func `values for key returns nil when absent`() {

            let headers = Headers()

            #expect(headers.values(forKey: .accept) == nil)
        }

        @Test
        func `plus operator`() {

            let lhs: Headers = [.accept: "application/json"]
            let rhs: Headers = [.contentType: "text/plain"]
            let combined = lhs + rhs

            #expect(combined.values(forKey: .accept)?.values == ["application/json"])
            #expect(combined.values(forKey: .contentType)?.values == ["text/plain"])
        }

        @Test
        func `plus operator combines duplicate keys`() {

            let lhs: Headers = [.accept: "application/json"]
            let rhs: Headers = [.accept: "text/plain"]
            let combined = lhs + rhs

            #expect(combined.values(forKey: .accept)?.values == ["application/json", "text/plain"])
        }

        @Test
        func `sequence conformance`() {

            let headers: Headers = [.accept: "json"]
            let allHeaders = Array(headers)

            #expect(allHeaders.count == 1)
            #expect(allHeaders.first?.key == .accept)
        }

        @Test
        func `combining duplicate keys accumulates values`() {

            let firstHeader = Headers.Header(
                key: .accept,
                value: "application/json"
            )
            let secondHeader = Headers.Header(
                key: .accept,
                value: "text/plain"
            )
            let combined = Headers([firstHeader, secondHeader])

            #expect(combined.values(forKey: .accept)?.values == ["application/json", "text/plain"])
        }
    }
}
