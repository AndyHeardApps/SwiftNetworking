import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Empty associated value` {

        @Test
        func `description`() {

            let val = EmptyAssociatedValue()

            #expect(val.description == "")
        }
    }
}
