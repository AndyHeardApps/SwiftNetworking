
struct TupleComponent<each Content> {
    
    // MARK: - Properties
    private let content: (repeat each Content)
    
    // MARK: - Initializer
    init(_ content: repeat each Content) {
        self.content = (repeat each content)
    }
    
    func appending<Component>(_ component: Component) -> TupleComponent<(repeat each Content, Component)> {
        let newContent = (repeat each content, component)
        return TupleComponent<(repeat each Content, Component)>(newContent)
    }
}

// MARK: - Header representable
extension TupleComponent: HeaderRepresentable
where repeat each Content: HeaderRepresentable
{
    
    var headers: [Headers.Header] {
        
        var headers: [Headers.Header] = []

        for content in repeat each self.content {
            headers.append(contentsOf: content.headers)
        }
        
        return headers
    }
}

// MARK: - Query representable
extension TupleComponent: QueryRepresentable
where repeat each Content: QueryRepresentable
{
    
    var queryItems: [Query.Item] {
        
        var queryItems: [Query.Item] = []

        for content in repeat each self.content {
            queryItems.append(contentsOf: content.queryItems)
        }
        
        return queryItems
    }
}

// MARK: - Path representable
extension TupleComponent: PathRepresentable
where repeat each Content: PathRepresentable
{
    
    var pathComponents: [String] {
        
        var pathComponents: [String] = []

        for content in repeat each self.content {
            pathComponents.append(contentsOf: content.pathComponents)
        }
        
        return pathComponents
    }
}

// MARK: - Custom string convertible
extension TupleComponent: CustomStringConvertible
where repeat each Content: CustomStringConvertible
{
    
    var description: String {
        
        var descriptions: [String] = []

        for content in repeat each self.content {
            descriptions.append(content.description)
        }
        
        return descriptions.joined(separator: "\n")
    }
}
