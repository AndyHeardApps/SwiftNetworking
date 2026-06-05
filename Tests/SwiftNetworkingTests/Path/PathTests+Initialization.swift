import Foundation
import Testing
@testable import SwiftNetworking

extension RequestPath {

    @Suite
    struct Initialization {

        @Test
        func `empty init`() {

            let path = Path([])

            #expect(path.pathComponents.isEmpty)
        }

        @Test
        func `string literal slash splitting`() {

            let path: Path = "users/profile"

            #expect(path.pathComponents == ["users", "profile"])
        }

        @Test
        func `string literal strips leading trailing slashes`() {

            let path: Path = "/users/profile/"

            #expect(path.pathComponents == ["users", "profile"])
        }

        @Test
        func `string literal strips empty segments`() {

            let path: Path = "users//profile"

            #expect(path.pathComponents == ["users", "profile"])
        }

        @Test
        func `array literal init`() {

            let path: Path = ["users", "profile"]

            #expect(path.pathComponents == ["users", "profile"])
        }

        @Test
        func `array literal with slashed strings`() {

            let path: Path = ["users/profile"]

            #expect(path.pathComponents == ["users", "profile"])
        }

        @Test
        func `array init splits components`() {

            let path = Path(["users/profile", "settings"])

            #expect(path.pathComponents == ["users", "profile", "settings"])
        }

        @Test
        func `builder init`() {

            let path = Path {
                "users"
                "profile"
            }

            #expect(path.pathComponents == ["users", "profile"])
        }
    }
}
