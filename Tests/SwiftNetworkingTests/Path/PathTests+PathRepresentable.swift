import Foundation
import Testing
@testable import SwiftNetworking

extension RequestPath {

    @Suite
    struct `Path representable` {

        @Test
        func `string conformance`() {

            let string = "users/profile"

            #expect(string.pathComponents == ["users", "profile"])
        }

        @Test
        func `array conformance`() {

            let arr: [String] = ["users/profile", "settings"]

            #expect(arr.pathComponents == ["users", "profile", "settings"])
        }

        @Test
        func `array via request`() throws {

            try assertRequest {
                Endpoint().path(["users", "profile"] as [String])
            } expected: {
                $0.path = ["users", "profile"]
            }
        }

        @Test
        func `description percent encodes spaces`() {

            let path = Path(["my folder", "file name"])

            #expect(path.description == "my%20folder/file%20name")
        }

        @Test
        func `default description`() {

            let rep = CustomPathRepresentable(pathComponents: ["users", "my profile"])

            #expect(rep.description == "users/my%20profile")
        }
    }
}
