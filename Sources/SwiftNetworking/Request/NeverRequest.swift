
/// A ``Request`` type used as a bottom type where a body is never reached.
///
/// `NeverRequest` is used as the ``Request/Body`` associated type for leaf nodes
/// like ``PrimativeRequest``, where the body property is never actually accessed
/// during rendering.
public struct NeverRequest {}

// MARK: - Request
extension NeverRequest: Request {

    public var body: NeverRequest {
        fatalError("NeverRequest has no body")
    }

    public var decoder: DataResponse {
        DataResponse()
    }
}
