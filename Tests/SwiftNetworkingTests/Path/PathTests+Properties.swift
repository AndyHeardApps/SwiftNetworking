import Foundation
import Testing
@testable import SwiftNetworking

extension RequestPath {

    @Suite
    struct Properties {

        @Test
        func `last path component`() {

            let path: Path = "users/profile"

            #expect(path.lastPathComponent == "profile")
        }

        @Test
        func `last path component on empty`() {

            let path = Path([])

            #expect(path.lastPathComponent == "")
        }

        @Test
        func `full path`() {

            let path: Path = "users/profile"

            #expect(path.fullPath == "users/profile")
        }

        @Test
        func `full path percent encoding`() {

            let path = Path(["users", "my profile"])

            #expect(path.fullPath == "users/my%20profile")
        }
    }
}
