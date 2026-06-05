import Foundation
import Testing
@testable import SwiftNetworking

extension RequestPath {

    @Suite
    struct Operators {

        @Test
        func `plus operator`() {

            let lhs: Path = "users"
            let rhs: Path = "profile"
            let combined = lhs + rhs

            #expect(combined.pathComponents == ["users", "profile"])
        }

        @Test
        func `plus operator with string representable`() {

            let lhs: Path = "users"
            let combined = lhs + "profile"

            #expect(combined.pathComponents == ["users", "profile"])
        }

        @Test
        func `description`() {

            let path: Path = "users/profile"

            #expect(path.description == "users/profile")
        }
    }
}
