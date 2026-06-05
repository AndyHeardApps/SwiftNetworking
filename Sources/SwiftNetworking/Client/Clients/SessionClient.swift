import Foundation

/// A ``Client`` backed by a ``NetworkSession``.
///
/// `SessionClient` is the standard starting point for building a networking stack. Wrap a
/// `URLSessionNetworkSession` (or a custom ``NetworkSession``) and chain DSL modifiers to configure it:
///
/// ```swift
/// let client = SessionClient(URLSessionNetworkSession())
///     .baseURL(#url("https://api.example.com"))
///     .timeout(.seconds(30))
///     .logging()
/// ```
///
/// - SeeAlso: ``NetworkSession``, ``URLSessionNetworkSession``, ``Client``
public struct SessionClient<Session: NetworkSession>: Client {

    // MARK: - Properties
    public let session: Session

    // MARK: - Initializer
    public init(_ session: Session) {
        self.session = session
    }

    // MARK: - Client
    public func _execute(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<Data> {

        switch request.body {
        case let .upload(uploadBody):
            let task = session.uploadTask(
                for: request,
                from: uploadBody
            )
            TransferMonitorStorage.current?.attach(task)
            task.resume()
            return try await task.response()
        case .inline, .none:
            let task = session.dataTask(for: request)
            TransferMonitorStorage.current?.attach(task)
            task.resume()
            return try await task.response()
        }
    }

    public func _executeDownload(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<URL> {

        let task = session.downloadTask(for: request)
        TransferMonitorStorage.current?.attach(task)
        task.resume()
        return try await task.response()
    }
}
