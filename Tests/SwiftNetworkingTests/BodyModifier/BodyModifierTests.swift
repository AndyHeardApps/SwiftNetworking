import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct BodyModification {
}

// MARK: - Uppercase body modifier
extension BodyModification {

    struct UppercaseBodyModifier: BodyModifier {

        // MARK: Functions
        func modify(body: Data?) throws(SwiftNetworkingError) -> Data? {

            guard let body else {
                return nil
            }

            return String(
                decoding: body,
                as: UTF8.self
            )
            .uppercased()
            .data(using: .utf8)
        }
    }
}

// MARK: - Throwing body modifier
extension BodyModification {

    struct ThrowingBodyModifier: BodyModifier {

        // MARK: Functions
        func modify(body: Data?) throws(SwiftNetworkingError) -> Data? {

            throw .unknown(URLError(.badURL))
        }
    }
}
