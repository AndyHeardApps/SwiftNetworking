import Testing
@testable import SwiftNetworking

extension Components {

    @Suite
    struct `Connection tag` {

        @Test
        func `descriptions`() {

            #expect(ConnectionTag.keepAlive.description == "keepAlive")
            #expect(ConnectionTag.close.description == "close")
        }
    }
}
