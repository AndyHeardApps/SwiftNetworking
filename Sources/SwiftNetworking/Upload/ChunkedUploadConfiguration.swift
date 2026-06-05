/// Tuning parameters for ``ResumableUploader``.
///
/// Pass a custom configuration to ``ResumableUploader/init(client:strategy:configuration:)``
/// to override the defaults:
///
/// ```swift
/// let config = ChunkedUploadConfiguration(
///     chunkSize: 10 * 1024 * 1024,
///     maxConcurrentParts: 4
/// )
/// let uploader = ResumableUploader(client: client, strategy: strategy, configuration: config)
/// ```
///
/// - SeeAlso: ``ResumableUploader``
public struct ChunkedUploadConfiguration: Sendable, Hashable {

    // MARK: - Properties

    /// The maximum number of bytes per chunk. Defaults to 5 MiB.
    public let chunkSize: Int64

    /// The maximum number of part uploads to run concurrently. Defaults to 1 (serial).
    public let maxConcurrentParts: Int

    // MARK: - Initializer

    /// Creates a chunked upload configuration.
    ///
    /// - Parameters:
    ///   - chunkSize: Bytes per chunk. Defaults to 5 MiB (5 × 1024 × 1024).
    ///   - maxConcurrentParts: Maximum number of concurrent part uploads. Defaults to 1.
    public init(
        chunkSize: Int64 = 5 * 1024 * 1024,
        maxConcurrentParts: Int = 1
    ) {

        self.chunkSize = chunkSize
        self.maxConcurrentParts = maxConcurrentParts
    }
}
