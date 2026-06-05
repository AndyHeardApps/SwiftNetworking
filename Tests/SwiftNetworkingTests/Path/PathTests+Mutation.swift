import Foundation
import Testing
@testable import SwiftNetworking

extension RequestPath {

    @Suite
    struct Mutation {

        @Test
        func `append mutating`() {

            var path: Path = "users"
            path.append(pathComponent: "profile")

            #expect(path.pathComponents == ["users", "profile"])
        }

        @Test
        func `append mutating with slash`() {

            var path: Path = "users"
            path.append(pathComponent: "a/b")

            #expect(path.pathComponents == ["users", "a", "b"])
        }

        @Test
        func `appending non mutating`() {

            let original: Path = "users"
            let updated = original.appending(pathComponent: "profile")

            #expect(original.pathComponents == ["users"])
            #expect(updated.pathComponents == ["users", "profile"])
        }

        @Test
        func `append path components mutating`() {

            var path: Path = "users"
            path.append(pathComponents: ["profile", "settings"])

            #expect(path.pathComponents == ["users", "profile", "settings"])
        }

        @Test
        func `appending path components non mutating`() {

            let original: Path = "users"
            let updated = original.appending(pathComponents: ["profile", "settings"])

            #expect(original.pathComponents == ["users"])
            #expect(updated.pathComponents == ["users", "profile", "settings"])
        }

        @Test
        func `drop last mutating`() {

            var path: Path = "users/profile"
            let dropped = path.dropLast()

            #expect(dropped == "profile")
            #expect(path.pathComponents == ["users"])
        }

        @Test
        func `drop last on empty returns nil`() {

            var path = Path([])
            let dropped = path.dropLast()

            #expect(dropped == nil)
            #expect(path.pathComponents.isEmpty)
        }

        @Test
        func `dropping last non mutating`() {

            let original: Path = "users/profile"
            let updated = original.droppingLast()

            #expect(original.pathComponents == ["users", "profile"])
            #expect(updated.pathComponents == ["users"])
        }

        @Test
        func `dropping last on empty`() {

            let path = Path([])
            let result = path.droppingLast()

            #expect(result.pathComponents.isEmpty)
        }
    }
}
