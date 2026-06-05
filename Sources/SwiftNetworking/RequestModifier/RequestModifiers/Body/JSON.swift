import Foundation

struct JSON<Content> {

    // MARK: - Properties
    @Config(\.jsonEncodingOptions) private var jsonEncodingOptions
    private let content: Content

    // MARK: - Initializer
    init(_ content: Content) {
        self.content = content
    }
}

// MARK: - Body content
extension JSON: BodyContent {
 
    var contentType: ContentType {
        .json
    }
    
    consuming func body() throws(SwiftNetworkingError) -> Data? {
        
        guard JSONSerialization.isValidJSONObject(content) else {
            throw .encoding(.invalidJSONObject(String(describing: content)))
        }
        
        do {
            return try JSONSerialization.data(
                withJSONObject: content,
                options: jsonEncodingOptions
            )
        } catch {
            throw .encoding(
                .jsonSerializationFailed(
                    String(describing: content),
                    error
                )
            )
        }
    }
}

// MARK: - Custom string convertible
extension JSON: CustomStringConvertible where Content: CustomStringConvertible {
    
    var description: String {

        """
        JSON {
        \(content.description.inset(by: 1))
        }
        """
    }
}

// MARK: - Wrapper methods
extension [String : Any] {
    
    public var modifiable: some BodyContent {
        JSON(self)
    }
}

extension [Any] {
    
    public var modifiable: some BodyContent {
        JSON(self)
    }
}
