import Foundation

/// A type that transforms a ``Response`` from one content type to another.
///
/// `ResponseModifier` is the mechanism behind all response-decoding methods —
/// `.decode(_:)`, `.decodeVoid()`, `.decodeString(encoding:)`, and `.response(_:)`.
/// Each of those produces a ``ResponseRequest`` that carries the modifier.
///
/// Implement `ResponseModifier` to apply custom decoding or response transformations:
///
/// ```swift
/// struct LoggingDecoder<Upstream: ResponseModifier>: ResponseModifier {
///     let upstream: Upstream
///
///     func modify(_ response: consuming Response<Upstream.Input>) throws(SwiftNetworkingError) -> Response<Upstream.Output> {
///         print("Received \(response.statusCode)")
///         return try upstream.modify(consume response)
///     }
/// }
/// ```
///
/// - SeeAlso: ``Request/decode(_:)``, ``Request/decodeVoid()``, ``Request/response(_:)``
public protocol ResponseModifier<Input, Output> {

    // MARK: - Associated types

    /// The input content type — always `Data` for a top-level decoder.
    associatedtype Input

    /// The decoded output type.
    associatedtype Output

    // MARK: - Functions

    /// Transforms a ``Response`` from ``Input`` content to ``Output`` content.
    ///
    /// - Parameter response: The raw response to transform.
    /// - Returns: A new response with ``Output`` content.
    /// - Throws: A ``SwiftNetworkingError`` if decoding fails.
    func modify(_ response: consuming Response<Input>) throws(SwiftNetworkingError) -> Response<Output>
}
