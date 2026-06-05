import Foundation

/// A type-erased ``Client`` that hides the concrete client type.
///
/// Use ``Client/eraseToAnyClient()`` to erase the type when you need to store a client
/// in a property or break a generic dependency:
///
/// ```swift
/// struct APIService {
///     let client: AnyClient
///
///     init(client: some Client) {
///         self.client = client.eraseToAnyClient()
///     }
/// }
/// ```
///
/// - SeeAlso: ``Client/eraseToAnyClient()``
public struct AnyClient: Client {

    // MARK: - Properties
    @usableFromInline
    let _run: @Sendable (PreparedRequest) async throws(SwiftNetworkingError) -> Response<Data>

    @usableFromInline
    let _runDownload: @Sendable (PreparedRequest) async throws(SwiftNetworkingError) -> Response<URL>

    public let _configuration: ConfigurationValues

    // MARK: - Initializers
    @inlinable
    public init(_ client: some Client) {

        self._run = { request throws(SwiftNetworkingError) in
            try await client._execute(request)
        }

        self._runDownload = { request throws(SwiftNetworkingError) in
            try await client._executeDownload(request)
        }

        self._configuration = client._configuration
    }

    @inlinable
    public init(_ client: AnyClient) {
        self = client
    }

    // MARK: - Client
    @inlinable
    public func _execute(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<Data> {
        try await _run(request)
    }

    @inlinable
    public func _executeDownload(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<URL> {
        try await _runDownload(request)
    }
}

// MARK: - DSL
extension Client {

    /// Wraps this client in an ``AnyClient`` type eraser.
    ///
    /// - Returns: An ``AnyClient`` that forwards all calls to `self`.
    @inlinable
    public func eraseToAnyClient() -> AnyClient {
        AnyClient(self)
    }
}
