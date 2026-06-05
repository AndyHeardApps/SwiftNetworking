import Testing
@testable import SwiftNetworking

extension HeaderFields {

    @Suite
    struct Remove {

        @Test
        func `mutating`() {

            var headers: Headers = [.accept: "application/json"]
            let removed = headers.remove(key: .accept)

            #expect(removed?.values == ["application/json"])
            #expect(headers.values(forKey: .accept) == nil)
        }

        @Test
        func `non mutating`() {

            let headers: Headers = [.accept: "application/json"]
            let updated = headers.removing(key: .accept)

            #expect(headers.values(forKey: .accept)?.values == ["application/json"])
            #expect(updated.values(forKey: .accept) == nil)
        }

        @Test
        func `keys mutating`() {

            var headers: Headers = [.accept: "json"]
            headers.append(
                key: .contentType,
                value: "text"
            )
            let removed = headers.remove(keys: [.accept, .contentType])

            #expect(removed.count == 2)
            #expect(headers.values(forKey: .accept) == nil)
            #expect(headers.values(forKey: .contentType) == nil)
        }

        @Test
        func `keys non mutating`() {

            var headers = Headers()
            headers.append(
                key: .accept,
                value: "json"
            )
            headers.append(
                key: .contentType,
                value: "text"
            )
            let updated = headers.removing(keys: [.accept])

            #expect(headers.values(forKey: .accept) != nil)
            #expect(updated.values(forKey: .accept) == nil)
            #expect(updated.values(forKey: .contentType) != nil)
        }

        @Test
        func `keys with missing key`() {

            var headers: Headers = [.accept: "application/json"]
            let removed = headers.remove(keys: [.accept, .contentType])

            #expect(removed.count == 1)
            #expect(headers.values(forKey: .accept) == nil)
        }
    }
}
