
/// A result builder that composes ``PathRepresentable`` values into a ``Path``.
///
/// Use this with the ``Request/path(_:)-PathBuilder`` overload to assemble URL path segments
/// using declarative DSL syntax:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path {
///         "users"
///         "123"
///         "profile"
///     }
/// ```
///
/// Any type that conforms to ``PathRepresentable`` — including `String` and `Path` — can
/// appear as a statement in the closure.
///
/// - SeeAlso: ``Path``, ``PathRepresentable``
@resultBuilder
public struct PathBuilder {
    
    @inlinable
    public static func buildExpression(
        _ expression: some PathRepresentable
    ) -> some PathRepresentable {
        expression
    }

    @inlinable
    public static func buildBlock() -> some PathRepresentable {
        Path([])
    }

    @inlinable
    public static func buildBlock(
        _ components: some PathRepresentable
    ) -> some PathRepresentable {
        components
    }
    
    public static func buildBlock<each Component: PathRepresentable>(
        _ components: repeat each Component
    ) -> some PathRepresentable {
        TupleComponent(repeat each components)
    }
    
    public static func buildOptional(
        _ component: (some PathRepresentable)?
    ) -> some PathRepresentable {
        OptionalComponent(component)
    }
    
    public static func buildEither<TrueContent, FalseContent>(
        first: TrueContent
    ) -> _ConditionalComponent<TrueContent, FalseContent>
    where TrueContent: PathRepresentable,
          FalseContent: PathRepresentable
    {
        _ConditionalComponent<TrueContent, FalseContent>(trueContent: first)
    }
    
    public static func buildEither<TrueContent, FalseContent>(
        second: FalseContent
    ) -> _ConditionalComponent<TrueContent, FalseContent>
    where TrueContent: PathRepresentable,
          FalseContent: PathRepresentable
    {
        _ConditionalComponent<TrueContent, FalseContent>(falseContent: second)
    }
    
    public static func buildArray(_ components: [some PathRepresentable]) -> some PathRepresentable {
        Path(components.flatMap(\.pathComponents))
    }
    
    @inlinable
    public static func buildFinalResult(
        _ component: some PathRepresentable
    ) -> Path {
        Path(component.pathComponents)
    }
}
