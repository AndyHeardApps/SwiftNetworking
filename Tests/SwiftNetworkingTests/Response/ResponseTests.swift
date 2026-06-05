import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct `Response pipeline` {

    // MARK: - Helpers
    static func itemData(
        id: Int = 1,
        name: String = "a"
    ) throws -> Data {

        let item = Item(
            id: id,
            name: name
        )
        return try JSONEncoder().encode(item)
    }
}

// MARK: - Item
extension `Response pipeline` {

    struct Item: Codable, Equatable {

        // MARK: Properties
        let id: Int
        let name: String
    }
}

// MARK: - Typed request
extension `Response pipeline` {

    struct TypedRequest: Request {

        // MARK: Body
        var body: some Request<Item> {
            Endpoint()
                .decode(Item.self)
        }
    }
}
