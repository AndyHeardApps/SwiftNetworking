import Foundation

struct OptionalComponent<Content> {
    
    // MARK: - Properties
    private let content: Content?
    
    // MARK: - Initializer
    init(_ content: Content?) {
        self.content = content
    }
}

// MARK: - Header representable
extension OptionalComponent: HeaderRepresentable
where Content: HeaderRepresentable
{
    
    var headers: [Headers.Header] {
        content.map { Array($0.headers) } ?? []
    }
}

// MARK: - Query representable
extension OptionalComponent: QueryRepresentable
where Content: QueryRepresentable
{
    
    var queryItems: [Query.Item] {
        content.map { Array($0.queryItems) } ?? []
    }
}

// MARK: - Path representable
extension OptionalComponent: PathRepresentable
where Content: PathRepresentable
{
    
    var pathComponents: [String] {
        content?.pathComponents ?? []
    }
}

// MARK: - Custom string convertible
extension OptionalComponent: CustomStringConvertible
where Content: CustomStringConvertible
{
    
    var description: String {
        content.map(\.description) ?? "nil"
    }
}
