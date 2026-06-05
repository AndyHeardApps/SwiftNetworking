import Foundation

struct BodyPlan {

    // MARK: - Properties
    let modify: (Data?) throws(SwiftNetworkingError) -> Data?
    let modifyContentType: (ContentType) -> ContentType

    // MARK: - Initializer
    init(_ modifier: some BodyModifier) {
        self.modify = modifier.modify
        self.modifyContentType = modifier.modifyContentType
    }
}
