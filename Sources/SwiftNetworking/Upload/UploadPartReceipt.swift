/// An acknowledgement that a single upload part was accepted by the server.
///
/// Returned by ``ResumableUploadStrategy/receipt(from:chunk:)`` after each part is
/// successfully uploaded. Receipts are collected and passed to
/// ``ResumableUploadStrategy/finalize(_:)`` once all parts are complete. Persist receipts
/// externally to resume an interrupted upload.
///
/// - SeeAlso: ``ResumableUploader``, ``ResumableUploadStrategy``
public struct UploadPartReceipt: Sendable, Hashable {

    // MARK: - Properties

    /// The zero-based index of the chunk this receipt corresponds to.
    public let index: Int

    /// The `ETag` response header from the part upload, if present.
    ///
    /// Required when finalising uploads to S3-compatible APIs.
    public let etag: String?

    // MARK: - Initializer
    public init(
        index: Int,
        etag: String? = nil
    ) {

        self.index = index
        self.etag = etag
    }
}
