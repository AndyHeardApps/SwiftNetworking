
/// The accumulated request state passed into a ``RequestModifier``.
///
/// `RequestModifierContent` is the `Input` type that every ``RequestModifier``
/// receives in its `body(_:)` call. It represents everything the upstream request
/// chain has built so far, and it itself conforms to ``Request`` — so you can apply
/// further modifier methods on it inside a modifier's `body` implementation.
///
/// - SeeAlso: ``RequestModifier``
public struct RequestModifierContent {

    // MARK: - Properties

    @usableFromInline
    let node: RequestNode

    // MARK: - Initializer

    @inlinable
    init(_ node: consuming RequestNode) {
        self.node = node
    }
}

// MARK: - Custom string convertible
extension RequestModifierContent: CustomStringConvertible {

    /// A debug description of the accumulated request node.
    public var description: String {
        node.description
    }
}

// MARK: - Request
extension RequestModifierContent: Request {

    @inlinable
    public var body: some Request {
        PrimativeRequest(node)
    }

    @inlinable
    public var decoder: DataResponse {
        DataResponse()
    }
}
