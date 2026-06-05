
/// A result builder that composes ``QueryRepresentable`` values into a ``Query``.
///
/// Use this with the ``Request/query(_:)-QueryBuilder`` overload to assemble URL query
/// parameters using declarative DSL syntax:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path("search")
///     .query {
///         Query.Item(key: "q", values: ["swift"])
///         Query.Item(key: "limit", values: ["20"])
///     }
/// ```
///
/// - SeeAlso: ``Query``, ``Query/Item``, ``QueryRepresentable``
@resultBuilder
public struct QueryBuilder {
        
    @inlinable
    public static func buildExpression(
        _ expression: some QueryRepresentable
    ) -> some QueryRepresentable {
        expression
    }

    public static func buildBlock() -> some QueryRepresentable {
        Query([:])
    }

    @inlinable
    public static func buildBlock(
        _ components: some QueryRepresentable
    ) -> some QueryRepresentable {
        components
    }
    
    public static func buildBlock<each Component: QueryRepresentable>(
        _ components: repeat each Component
    ) -> some QueryRepresentable {
        TupleComponent(repeat each components)
    }
    
    public static func buildOptional(
        _ component: (some QueryRepresentable)?
    ) -> some QueryRepresentable {
        OptionalComponent(component)
    }
    
    public static func buildEither<TrueContent, FalseContent>(
        first: TrueContent
    ) -> _ConditionalComponent<TrueContent, FalseContent>
    where TrueContent: QueryRepresentable,
          FalseContent: QueryRepresentable
    {
        _ConditionalComponent<TrueContent, FalseContent>(trueContent: first)
    }
    
    public static func buildEither<TrueContent, FalseContent>(
        second: FalseContent
    ) -> _ConditionalComponent<TrueContent, FalseContent>
    where TrueContent: QueryRepresentable,
          FalseContent: QueryRepresentable
    {
        _ConditionalComponent<TrueContent, FalseContent>(falseContent: second)
    }
    
    public static func buildArray(_ components: [some QueryRepresentable]) -> some QueryRepresentable {
        Query(combining: components.flatMap(\.queryItems))
    }
    
    public static func buildFinalResult(
        _ component: some QueryRepresentable
    ) -> Query {
        Query(combining: component.queryItems)
    }
}
