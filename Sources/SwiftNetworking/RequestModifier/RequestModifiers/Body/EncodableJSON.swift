import Foundation

struct EncodableJSON<Content: Encodable> {

    // MARK: - Properties
    private let content: Content
    @Config(\.jsonEncoder) private var encoder

    // MARK: - Initializer
    init(_ content: Content) {
        self.content = content
    }
}

// MARK: - Body content
extension EncodableJSON: BodyContent {
    
    var contentType: ContentType {
        .json
    }
    
    consuming func body() throws(SwiftNetworkingError) -> Data? {

        do {
            return try encoder.encode(content)
        } catch let error as EncodingError {
            throw .encoding(.swiftEncodingError(error))
        } catch {
            throw .unknown(error)
        }
    }
}

// MARK: - Custom string convertible
extension EncodableJSON: CustomStringConvertible where Content: CustomStringConvertible {
    
    var description: String {

        """
        JSON {
        \(content.description.inset(by: 1))
        }
        """
    }
}

// MARK: - Wrapper method
extension Encodable {
    
    public var modifiable: some BodyContent {
        EncodableJSON(self)
    }
}
