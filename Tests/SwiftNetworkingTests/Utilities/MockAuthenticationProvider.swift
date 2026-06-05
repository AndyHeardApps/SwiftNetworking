import Foundation
@testable import SwiftNetworking

final class MockAuthenticationProvider: AuthenticationProvider, @unchecked Sendable {

    // MARK: - Configuration
    var headerKey: Headers.Key = .authorization
    var headerValue: String = "mock-token"
    var authenticateError: SwiftNetworkingError?
    var refreshError: SwiftNetworkingError?

    // MARK: - Inspection
    var authenticateCallCount = 0
    var refreshCallCount = 0

    // MARK: - AuthenticationProvider
    func authenticate(
        _ request: PreparedRequest
    ) async throws(SwiftNetworkingError) -> PreparedRequest {

        authenticateCallCount += 1

        if let error = authenticateError { throw error }
        var modified = request
        modified.headers = (modified.headers ?? Headers())
            .appending(
                key: headerKey,
                value: headerValue
            )
        return modified
    }

    func refresh() async throws(SwiftNetworkingError) {
        refreshCallCount += 1

        if let error = refreshError { throw error }
    }
}
