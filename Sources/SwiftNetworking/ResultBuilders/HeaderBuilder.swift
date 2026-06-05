
/// A result builder that composes ``HeaderRepresentable`` values into a ``Headers`` collection.
///
/// Use this with the ``Request/headers(_:)-7xhj3`` overload to combine header fields from
/// multiple sources using declarative DSL syntax:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .headers {
///         Headers.Header(key: .accept, value: "application/json")
///         Headers.Header(key: .contentLanguage, value: "en-US")
///     }
/// ```
///
/// - SeeAlso: ``Headers``, ``Headers/Header``, ``HeaderRepresentable``
@resultBuilder
public struct HeaderBuilder {
    
    @inlinable
    public static func buildExpression(
        _ expression: some HeaderRepresentable
    ) -> some HeaderRepresentable {
        expression
    }

    public static func buildBlock() -> some HeaderRepresentable {
        Headers([:])
    }

    @inlinable
    public static func buildBlock(
        _ components: some HeaderRepresentable
    ) -> some HeaderRepresentable {
        components
    }
    
    public static func buildBlock<each Component: HeaderRepresentable>(
        _ components: repeat each Component
    ) -> some HeaderRepresentable {
        TupleComponent(repeat each components)
    }
    
    public static func buildOptional(
        _ component: (some HeaderRepresentable)?
    ) -> some HeaderRepresentable {
        OptionalComponent(component)
    }
        
    public static func buildEither<TrueContent, FalseContent>(
        first: TrueContent
    ) -> _ConditionalComponent<TrueContent, FalseContent>
    where TrueContent: HeaderRepresentable,
          FalseContent: HeaderRepresentable
    {
        _ConditionalComponent<TrueContent, FalseContent>(trueContent: first)
    }
    
    public static func buildEither<TrueContent, FalseContent>(
        second: FalseContent
    ) -> _ConditionalComponent<TrueContent, FalseContent>
    where TrueContent: HeaderRepresentable,
          FalseContent: HeaderRepresentable
    {
        _ConditionalComponent<TrueContent, FalseContent>(falseContent: second)
    }
    
    public static func buildArray(_ components: [some HeaderRepresentable]) -> some HeaderRepresentable {
        Headers(combining: components.flatMap(\.headers))
    }

    public static func buildFinalResult(
        _ component: some HeaderRepresentable
    ) -> Headers {
        Headers(combining: component.headers)
    }
}
