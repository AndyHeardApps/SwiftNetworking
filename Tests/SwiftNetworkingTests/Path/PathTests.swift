import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct RequestPath {}

// MARK: - Custom path representable
extension RequestPath {

    struct CustomPathRepresentable: PathRepresentable, CustomStringConvertible {

        let pathComponents: [String]
    }
}
