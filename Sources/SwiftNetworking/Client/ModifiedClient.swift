import Foundation

/// The concrete ``Client`` type produced by wrapping a client with a ``ClientModifier``.
///
/// Created by ``Client/modifier(_:)``; you do not construct this directly.
@usableFromInline
struct ModifiedClient<Upstream: Client, Modifier: ClientModifier>: Client {

    // MARK: - Properties
    @usableFromInline
    let upstream: Upstream
    @usableFromInline
    let modifier: Modifier

    // MARK: - Initializer
    @usableFromInline
    init(
        upstream: Upstream,
        modifier: Modifier
    ) {
        self.upstream = upstream
        self.modifier = modifier
    }

    // MARK: - Client
    @usableFromInline
    func _execute(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<Data> {

        let upstream = self.upstream
        let next = ClientNext<Data> { (request: PreparedRequest) throws(SwiftNetworkingError) in
            try await upstream._execute(request)
        }

        return try await modifier.intercept(
            request,
            next: next
        )
    }

    @usableFromInline
    func _executeDownload(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> Response<URL> {

        let upstream = self.upstream
        let next = ClientNext<URL> { (request: PreparedRequest) throws(SwiftNetworkingError) in
            try await upstream._executeDownload(request)
        }

        return try await modifier.intercept(
            request,
            next: next
        )
    }

    @usableFromInline
    var _configuration: ConfigurationValues {
        upstream._configuration
    }
}
