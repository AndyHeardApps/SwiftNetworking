/// The result of a completed resumable upload.
///
/// Returned by ``ResumableUploader/upload(_:resuming:)`` when all parts have been sent
/// and the upload has been finalised. If the strategy's ``ResumableUploadStrategy/finalize(_:)``
/// returns `nil`, `finalResponse` will also be `nil`.
///
/// - SeeAlso: ``ResumableUploader``, ``ResumableUploadStrategy``
public struct ResumableUploadResult<Output> {

    // MARK: - Properties

    /// The receipts for all parts, sorted by ``UploadPartReceipt/index``.
    public let receipts: [UploadPartReceipt]

    /// The response from the finalization request, or `nil` if no finalization step was needed.
    public let finalResponse: Response<Output>?

    // MARK: - Initializer
    public init(
        receipts: [UploadPartReceipt],
        finalResponse: Response<Output>?
    ) {

        self.receipts = receipts
        self.finalResponse = finalResponse
    }
}

// MARK: - Sendable
extension ResumableUploadResult: Sendable where Output: Sendable {}
