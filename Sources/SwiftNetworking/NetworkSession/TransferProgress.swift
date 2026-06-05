import Foundation

/// A snapshot of byte-transfer progress for an in-flight ``NetworkTask``.
///
/// Received via the ``NetworkTask/progress`` async stream. Use ``fractionCompleted`` to
/// drive a progress bar, or the individual byte counts for custom display:
///
/// ```swift
/// for await progress in operation.progress {
///     progressBar.value = progress.fractionCompleted
/// }
/// ```
///
/// - SeeAlso: ``NetworkOperation/progress``, ``DownloadOperation/progress``
public struct TransferProgress: Sendable, Hashable {

    // MARK: - Properties

    /// The number of bytes sent so far in this transfer.
    public let bytesSent: Int64

    /// The total number of bytes expected to be sent, or `0` if unknown.
    public let totalBytesToSend: Int64

    /// The number of bytes received so far in this transfer.
    public let bytesReceived: Int64

    /// The total number of bytes expected to be received, or `0` if unknown.
    public let totalBytesExpected: Int64

    // MARK: - Initializer
    public init(
        bytesSent: Int64 = 0,
        totalBytesToSend: Int64 = 0,
        bytesReceived: Int64 = 0,
        totalBytesExpected: Int64 = 0
    ) {

        self.bytesSent = bytesSent
        self.totalBytesToSend = totalBytesToSend
        self.bytesReceived = bytesReceived
        self.totalBytesExpected = totalBytesExpected
    }

    // MARK: - Derived
    /// The overall transfer progress as a fraction in `[0, 1]`.
    ///
    /// Combines upload and download progress. Returns `0` when no total byte count is known.
    public var fractionCompleted: Double {

        let total = totalBytesToSend + totalBytesExpected

        guard total > 0 else {
            return 0
        }

        return Double(bytesSent + bytesReceived) / Double(total)
    }
}
