import Foundation

public struct _ConditionalComponent<TrueContent, FalseContent> {
    
    // MARK: - Properties
    private let content: Content
    
    // MARK: - Initializer
    init(trueContent: TrueContent) {
        self.content = .trueContent(trueContent)
    }
    
    init(falseContent: FalseContent) {
        self.content = .falseContent(falseContent)
    }
}

// MARK: - Content
extension _ConditionalComponent {

    private enum Content {

        // MARK: Cases
        case trueContent(TrueContent)
        case falseContent(FalseContent)
    }
}

// MARK: - Header representable
extension _ConditionalComponent: HeaderRepresentable
where TrueContent: HeaderRepresentable,
      FalseContent: HeaderRepresentable
{
    
    public var headers: [Headers.Header] {

        switch content {
        case let .trueContent(trueContent):
            Array(trueContent.headers)
        case let .falseContent(falseContent):
            Array(falseContent.headers)
        }
    }
}

// MARK: - Query representable
extension _ConditionalComponent: QueryRepresentable
where TrueContent: QueryRepresentable,
      FalseContent: QueryRepresentable
{
    
    public var queryItems: [Query.Item] {

        switch content {
        case let .trueContent(trueContent):
            Array(trueContent.queryItems)
        case let .falseContent(falseContent):
            Array(falseContent.queryItems)
        }
    }
}

// MARK: - Path representable
extension _ConditionalComponent: PathRepresentable
where TrueContent: PathRepresentable,
      FalseContent: PathRepresentable
{
    
    public var pathComponents: [String] {

        switch content {
        case let .trueContent(trueContent):
            trueContent.pathComponents
        case let .falseContent(falseContent):
            falseContent.pathComponents
        }
    }
}

// MARK: - Custom string convertible
extension _ConditionalComponent: CustomStringConvertible
where TrueContent: CustomStringConvertible,
      FalseContent: CustomStringConvertible
{
    
    public var description: String {

        switch content {
        case let .trueContent(trueContent):
            trueContent.description
        case let .falseContent(falseContent):
            falseContent.description
        }
    }
}
