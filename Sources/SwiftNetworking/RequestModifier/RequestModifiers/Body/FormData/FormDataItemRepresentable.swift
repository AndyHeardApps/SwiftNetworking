import Foundation

/// A type that can contribute a single part to a multipart form-data body.
///
/// Conform to this protocol to create reusable form-data part types. Wrap
/// the conformance in ``FormData/Item`` to include it in a ``FormData`` body:
///
/// ```swift
/// struct SignaturePart: FormDataItemRepresentable {
///     let name: String
///     let bytes: Data
///
///     var headers: Headers {
///         Headers.Header(key: .contentDisposition, value: "form-data; name=\"\(name)\"")
///         Headers.Header(key: .contentType, value: "application/octet-stream")
///     }
///
///     consuming func data() throws(SwiftNetworkingError) -> Data? { bytes }
/// }
/// ```
///
/// - SeeAlso: ``FormData/Item``, ``FormData``
public protocol FormDataItemRepresentable: ~Copyable {

    // MARK: - Properties

    /// The MIME headers for this part, including `Content-Disposition` and `Content-Type`.
    @HeaderBuilder var headers: Headers { get }

    // MARK: - Functions

    /// Returns the serialised body data for this part, or `nil` for an empty part.
    ///
    /// - Throws: ``SwiftNetworkingError`` if serialisation fails.
    consuming func data() throws(SwiftNetworkingError) -> Data?
}
