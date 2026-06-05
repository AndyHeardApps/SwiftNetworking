import Foundation

struct ModifiedBody<Content: BodyContent, Modifier: BodyModifier>: BodyContent {

    // MARK: - Properties
    let content: Content
    let modifier: Modifier
    
    // MARK: - Initializer
    init(
        content: consuming Content,
        modifier: consuming Modifier
    ) {
        self.content = consume content
        self.modifier = consume modifier
    }

    // MARK: - Custom string convertible
    var description: String {

        """
        ModifiedBody {
            content: \(String(describing: content))
            contentType: \(contentType)
        }
        """
    }

    // MARK: - Body content
    var contentType: ContentType {
        modifier.modifyContentType(content.contentType)
    }

    consuming func body() throws(SwiftNetworkingError) -> Data? {
        try modifier.modify(body: content.body())
    }
}
