
/// A noncopyable type that transforms a request during composition.
///
/// `RequestModifier` is the mechanism behind every DSL modifier method — `.method(_:)`,
/// `.headers(_:)`, `.body(_:)`, and so on. Each of those methods calls
/// ``Request/modifier(_:)`` internally, wrapping the request in a
/// ``ModifiedRequest``.
///
/// Implement `RequestModifier` to introduce custom request transformations:
///
/// ```swift
/// struct TraceModifier: RequestModifier {
///     let traceID: String
///     func body(_ content: consuming RequestModifierContent) -> some Request {
///         content.headers(["X-Trace-ID": traceID])
///     }
/// }
///
/// extension Request {
///     consuming func traceID(_ id: String) -> some Request<Output> {
///         modifier(TraceModifier(traceID: id))
///     }
/// }
/// ```
///
/// - Important: `RequestModifier` is noncopyable (`~Copyable`). Pass modifiers with
///   `consuming` semantics; do not hold references to them after calling `body(_:)`.
///
/// - SeeAlso: ``Request/modifier(_:)``, ``ModifiedRequest``
public protocol RequestModifier: ~Copyable {

    // MARK: - Associated types

    /// The type returned by ``body(_:)``.
    associatedtype Body: Request

    /// The content type passed into ``body(_:)``.
    typealias Input = RequestModifierContent

    // MARK: - Functions

    /// Transforms the incoming request content into a modified request.
    ///
    /// - Parameter content: The accumulated request state so far.
    /// - Returns: A request incorporating this modifier's transformation.
    borrowing func body(_ content: consuming Input) -> Body
}

// MARK: - Composition
extension Request {

    /// Wraps this request with a modifier.
    ///
    /// The primary extension point for adding transformations to a request. All
    /// built-in modifier methods (`.method(_:)`, `.headers(_:)`, etc.) call this internally.
    ///
    /// - Parameter modifier: The modifier to apply.
    /// - Returns: A new request that applies the modifier when rendered.
    @inlinable
    public consuming func modifier(
        _ modifier: consuming some RequestModifier
    ) -> some Request<Output> {

        ModifiedRequest(
            content: self,
            modifier: consume modifier
        )
    }
}
