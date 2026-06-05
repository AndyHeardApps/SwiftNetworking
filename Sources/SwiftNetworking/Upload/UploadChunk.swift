import Foundation

/// A single chunk of a multi-part upload, passed to ``ResumableUploadStrategy/part(for:)``.
///
/// The ``ResumableUploader`` splits the ``UploadSource`` into fixed-size chunks according to
/// ``ChunkedUploadConfiguration/chunkSize`` and passes each one to the strategy in turn.
/// Use ``range`` and ``totalSize`` to construct the `Content-Range` header for the part request.
///
/// - SeeAlso: ``ResumableUploadStrategy``, ``ResumableUploader``
public struct UploadChunk: Sendable, Hashable {

    // MARK: - Properties

    /// The zero-based index of this chunk within the full upload.
    public let index: Int

    /// The byte range of the source this chunk represents.
    public let range: Range<Int64>

    /// The total size of the upload source in bytes.
    public let totalSize: Int64

    /// The raw bytes for this chunk.
    public let data: Data

    // MARK: - Initializer
    public init(
        index: Int,
        range: Range<Int64>,
        totalSize: Int64,
        data: Data
    ) {

        self.index = index
        self.range = range
        self.totalSize = totalSize
        self.data = data
    }
}
