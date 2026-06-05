import Foundation
import Testing
@testable import SwiftNetworking

extension `Result builders` {

    @Suite
    struct PathBuilder {

        @Test
        func `empty`() {

            let path = Path { }

            #expect(path.pathComponents.isEmpty)
        }

        @Test
        func `single component`() {

            let path = Path { "users" }

            #expect(path.pathComponents == ["users"])
        }

        @Test
        func `multiple components`() {

            let path = Path {
                "users"
                "profile"
            }

            #expect(path.pathComponents == ["users", "profile"])
        }

        @Test
        func `three components`() {

            let path = Path {
                "a"
                "b"
                "c"
            }

            #expect(path.pathComponents == ["a", "b", "c"])
        }

        @Test
        func `conditional true`() {

            let flag = true
            let path = Path {
                if flag { "admin" } else { "users" }
            }

            #expect(path.pathComponents == ["admin"])
        }

        @Test
        func `conditional false`() {

            let flag = false
            let path = Path {
                if flag { "admin" } else { "users" }
            }

            #expect(path.pathComponents == ["users"])
        }

        @Test
        func `optional present`() {

            let segment: String? = "users"
            let path = Path {
                if let segment { segment }
            }

            #expect(path.pathComponents == ["users"])
        }

        @Test
        func `optional absent`() {

            let segment: String? = nil
            let path = Path {
                if let segment { segment }
            }

            #expect(path.pathComponents.isEmpty)
        }

        @Test
        func `slashed string is split`() {

            let path = Path { "users/profile" }

            #expect(path.pathComponents == ["users", "profile"])
        }

        @Test
        func `on request`() throws {

            try assertRequest {
                Endpoint().path {
                    "users"
                    "profile"
                }
            } expected: {
                $0.path = "users/profile"
            }
        }
    }
}
