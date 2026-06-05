import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct FormPayload {
}

// MARK: - Sample codable
extension FormPayload {

    struct SampleCodable: Codable {

        // MARK: Properties
        let id: Int
        let name: String
    }
}
