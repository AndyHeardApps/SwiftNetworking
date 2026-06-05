import Foundation

/// A ``NetworkTask`` for upload transfers that resolves to a ``Response`` carrying `Data`.
///
/// Created by ``NetworkSession/uploadTask(for:from:)``; you do not construct this directly.
///
/// - SeeAlso: ``NetworkTask``, ``DataNetworkTask``, ``NetworkSession``
public protocol UploadNetworkTask: NetworkTask {

    // MARK: - Functions

    /// Awaits the complete response after the upload finishes.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the upload or response fails.
    func response() async throws(SwiftNetworkingError) -> Response<Data>
}
