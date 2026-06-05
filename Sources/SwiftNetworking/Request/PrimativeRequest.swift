
/// The leaf node of a request composition tree, storing a fully built ``RequestNode``.
///
/// `PrimativeRequest` is the terminal value in every modifier chain. It is never
/// constructed directly; modifiers produce it by building a ``RequestNode`` and
/// wrapping it here so the renderer can walk the tree.
///
/// - SeeAlso: ``RequestNode``, ``RequestModifier``
@usableFromInline
struct PrimativeRequest {

    // MARK: - Properties

    @usableFromInline
    let storage: RequestNode

    // MARK: - Initializer

    @inlinable
    init(_ storage: consuming RequestNode) {
        self.storage = consume storage
    }
}

// MARK: - Custom string convertible
extension PrimativeRequest: CustomStringConvertible {

    @usableFromInline
    var description: String {
        storage.description
    }
}

// MARK: - Request
extension PrimativeRequest: Request {

    @usableFromInline
    var body: NeverRequest {
        fatalError()
    }

    @usableFromInline
    var decoder: DataResponse {
        DataResponse()
    }
}
