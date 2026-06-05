/// A strategy that controls how individual parts of a resumable upload are sent.
///
/// Implement `ResumableUploadStrategy` to support a specific multi-part upload API
/// (e.g. AWS S3 Multipart Upload or a custom ranged-PUT endpoint). ``RangedPutUploadStrategy``
/// is a ready-made implementation using `Content-Range` PUT requests.
///
/// ```swift
/// struct MyUploadStrategy: ResumableUploadStrategy {
///     func part(for chunk: UploadChunk) -> some Request<Data> {
///         Endpoint(#url("https://upload.example.com"))
///             .method(.put)
///             .path {
///                 "parts"
///                 chunk.index
///             }
///             .upload(chunk.data)
///     }
/// }
/// ```
///
/// Default implementations are provided for `start()`, `existingReceipts()`, `finalize(_:)`,
/// and `receipt(from:chunk:)` so you only need to implement `part(for:)` in most cases.
///
/// - SeeAlso: ``ResumableUploader``, ``RangedPutUploadStrategy``
public protocol ResumableUploadStrategy: Sendable {

    // MARK: - Associated types

    /// The request type used to upload each individual part.
    associatedtype PartRequest: Request

    /// The request type used to finalise the upload after all parts are sent. Defaults to `Endpoint`.
    associatedtype FinalizeRequest: Request = Endpoint

    // MARK: - Functions

    /// Called once before any parts are uploaded.
    ///
    /// Use this to initiate a multipart upload session and obtain an upload ID if required.
    /// The default implementation does nothing.
    func start() async throws(SwiftNetworkingError)

    /// Returns receipts for parts that have already been uploaded.
    ///
    /// Called before the upload begins so that already-completed parts can be skipped.
    /// The default implementation returns an empty array.
    func existingReceipts() async throws(SwiftNetworkingError) -> [UploadPartReceipt]

    /// Returns the request to use for uploading `chunk`.
    ///
    /// - Parameter chunk: The chunk describing the byte range and data to upload.
    func part(for chunk: UploadChunk) -> PartRequest

    /// Builds an ``UploadPartReceipt`` from the server's response to a part upload.
    ///
    /// The default implementation extracts the `ETag` response header.
    ///
    /// - Parameters:
    ///   - response: The server's response to the part request.
    ///   - chunk: The chunk that was uploaded.
    func receipt(
        from response: Response<PartRequest.Output>,
        chunk: UploadChunk
    ) -> UploadPartReceipt

    /// Returns the request to use to finalise the upload, or `nil` if no finalisation step is needed.
    ///
    /// The default implementation returns `nil`.
    ///
    /// - Parameter receipts: All collected part receipts, sorted by index.
    func finalize(_ receipts: [UploadPartReceipt]) -> FinalizeRequest?
}

// MARK: - Defaults
extension ResumableUploadStrategy {

    public func start() async throws(SwiftNetworkingError) {}

    public func existingReceipts() async throws(SwiftNetworkingError) -> [UploadPartReceipt] {
        []
    }

    public func finalize(_ receipts: [UploadPartReceipt]) -> FinalizeRequest? {
        nil
    }

    public func receipt(
        from response: Response<PartRequest.Output>,
        chunk: UploadChunk
    ) -> UploadPartReceipt {

        UploadPartReceipt(
            index: chunk.index,
            etag: response.headers.values(forKey: .etag)?.values.first
        )
    }
}
