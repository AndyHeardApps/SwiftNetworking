import Foundation
import Testing
@testable import SwiftNetworking

extension BodyModification {
    
    @Suite
    struct Plan {
        
        @Test
        func `init captures modifier's modify function`() throws {

            let plan = BodyPlan(UppercaseBodyModifier())

            let output = try plan.modify("hello".data(using: .utf8))

            #expect(output == "HELLO".data(using: .utf8))
        }
        
        @Test
        func `nil body passes through`() throws {

            let plan = BodyPlan(UppercaseBodyModifier())

            let output = try plan.modify(nil)

            #expect(output == nil)
        }
        
        @Test
        func `thrown error propagates through plan`() {

            let plan = BodyPlan(ThrowingBodyModifier())

            #expect {
                try plan.modify(Data())
            } throws: { error in
                guard case SwiftNetworkingError.unknown = error else {
                    return false
                }

                return true
            }
        }
    }
}
