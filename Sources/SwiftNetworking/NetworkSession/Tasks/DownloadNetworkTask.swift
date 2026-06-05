import Foundation

/// A ``NetworkTask`` for downloads that writes to a file and resolves to a ``Response`` carrying a `URL`.
///
/// Created by ``NetworkSession/downloadTask(for:)``; you do not construct this directly.
///
/// - SeeAlso: ``NetworkTask``, ``NetworkSession``
public protocol DownloadNetworkTask: NetworkTask {

    // MARK: - Functions

    /// Awaits the complete download response, with the downloaded file at the content `URL`.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the download fails.
    func response() async throws(SwiftNetworkingError) -> Response<URL>

    /// Cancels the download and returns data that can be used to resume it later.
    ///
    /// - Returns: Resume data for restarting the download, or `nil` if not available.
    func cancelProducingResumeData() async -> Data?
}
