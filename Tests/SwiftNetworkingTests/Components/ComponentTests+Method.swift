import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct Methods {

        @Test(arguments: zip(
            Method.allCases,
            ["GET", "PUT", "POST", "DELETE", "PATCH", "HEAD", "OPTIONS", "TRACE", "CONNECT"]
        ))
        func `description`(
            _ method: Method,
            _ expected: String
        ) {
            #expect(method.description == expected)
        }

        @Test
        func `all cases count`() {
            #expect(Method.allCases.count == 9)
        }

        // MARK: - Idempotency
        @Test(arguments: [Method.get, .head, .put, .delete, .options, .trace])
        func `idempotent methods report as idempotent`(_ method: Method) {
            #expect(method.isIdempotent)
        }

        @Test(arguments: [Method.post, .patch, .connect])
        func `non-idempotent methods report as non-idempotent`(_ method: Method) {
            #expect(!method.isIdempotent)
        }
    }
}
