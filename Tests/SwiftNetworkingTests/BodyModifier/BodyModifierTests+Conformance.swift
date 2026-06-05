import Foundation
import Testing
@testable import SwiftNetworking

extension BodyModification {
    
    @Suite
    struct Conformance {
        
        @Test
        func `conformance transforms data`() throws {

            let modifier = UppercaseBodyModifier()

            let output = try modifier.modify(body: "hello".data(using: .utf8))

            #expect(output == "HELLO".data(using: .utf8))
        }
        
        @Test
        func `nil body returns nil`() throws {

            let modifier = UppercaseBodyModifier()

            let output = try modifier.modify(body: nil)

            #expect(output == nil)
        }
        
        @Test
        func `thrown error propagates`() {

            #expect {
                try ThrowingBodyModifier().modify(body: Data())
            } throws: { error in
                guard case SwiftNetworkingError.unknown = error else {
                    return false
                }

                return true
            }
        }
    }
}
