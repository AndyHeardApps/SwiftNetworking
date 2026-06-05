import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct RedirectPolicyTests {

        @Test
        func `follow description`() {
            #expect(RedirectPolicy.follow.description == "follow")
        }

        @Test
        func `dontFollow description`() {
            #expect(RedirectPolicy.dontFollow.description == "dontFollow")
        }

        @Test
        func `custom description`() {
            let policy = RedirectPolicy.custom { _, _ in true }
            #expect(policy.description == "custom")
        }
    }
}
