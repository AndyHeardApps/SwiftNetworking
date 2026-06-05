import Foundation

/// A ``NetworkTask`` for standard data transfers that resolves to a ``Response`` carrying `Data`.
///
/// Created by ``NetworkSession/dataTask(for:)``; you do not construct this directly.
///
/// - SeeAlso: ``NetworkTask``, ``UploadNetworkTask``, ``NetworkSession``
public protocol DataNetworkTask: NetworkTask {

    // MARK: - Functions

    /// Awaits the complete response, returning the body as `Data`.
    ///
    /// - Throws: ``SwiftNetworkingError`` if the request fails.
    func response() async throws(SwiftNetworkingError) -> Response<Data>
}
