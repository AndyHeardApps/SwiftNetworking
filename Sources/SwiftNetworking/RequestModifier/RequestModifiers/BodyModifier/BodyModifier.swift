import Foundation

/// A transformation applied to a serialised HTTP body before the request is sent.
///
/// Implement this protocol to post-process a ``BodyContent`` value — for example, to apply
/// compression or encryption. Chain one or more modifiers onto a body using
/// ``BodyContent/modifier(_:)``, then pass the result to ``Request/body(_:)-83g4n``:
///
/// ```swift
/// struct GzipBodyModifier: BodyModifier {
///     func modify(body: Data?) throws(SwiftNetworkingError) -> Data? { ... }
///     func modifyContentType(_ contentType: ContentType) -> ContentType {
///         ContentType("application/gzip")
///     }
/// }
/// ```
///
/// - SeeAlso: ``BodyContent``, ``BodyContent/modifier(_:)``
public protocol BodyModifier {

    // MARK: - Functions

    /// Transforms the serialised body data.
    ///
    /// - Parameter body: The bytes produced by the upstream ``BodyContent``, or `nil` if it
    ///   produced no data.
    /// - Returns: The transformed data, or `nil` to send a request with no body.
    /// - Throws: ``SwiftNetworkingError`` if the transformation fails.
    func modify(body: Data?) throws(SwiftNetworkingError) -> Data?

    /// Adjusts the `Content-Type` header after body transformation.
    ///
    /// Override when your transformation changes the encoding — for example, a compression
    /// modifier changing `application/json` to `application/gzip`. The default implementation
    /// returns `contentType` unchanged.
    ///
    /// - Parameter contentType: The content type declared by the upstream ``BodyContent``.
    /// - Returns: The content type to write into the `Content-Type` request header.
    func modifyContentType(_ contentType: ContentType) -> ContentType
}

// MARK: - Defaults
extension BodyModifier {

    public func modifyContentType(_ contentType: ContentType) -> ContentType {
        contentType
    }
}
