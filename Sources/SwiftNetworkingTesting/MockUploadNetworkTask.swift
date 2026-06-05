import Foundation
import Synchronization
import SwiftNetworking

/// An `UploadNetworkTask` implementation returned by ``MockNetworkSession`` for upload requests.
///
/// Returned indirectly via ``MockNetworkSession/uploadTask(for:from:)`` — you do not typically
/// interact with it directly in tests. Use ``MockNetworkSession/uploadBodies`` to inspect the
/// upload payloads that were sent.
public final class MockUploadNetworkTask: UploadNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let result: Result<Response<Data>, SwiftNetworkingError>

    private let progressContinuation: AsyncStream<TransferProgress>.Continuation
    private let statusContinuation: AsyncStream<NetworkTaskStatus>.Continuation
    private let statusLock: Mutex<NetworkTaskStatus>

    public let progress: AsyncStream<TransferProgress>
    public let status: AsyncStream<NetworkTaskStatus>

    public var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(result: Result<Response<Data>, SwiftNetworkingError>) {

        self.result = result
        (progress, progressContinuation) = AsyncStream.makeStream()
        (status, statusContinuation) = AsyncStream.makeStream()
        statusLock = Mutex(.created)
        statusContinuation.yield(.created)
    }

    // MARK: - NetworkTask
    public func resume() {
        transition(to: .running)
    }

    public func cancel() {

        transition(to: .cancelled)
        progressContinuation.finish()
        statusContinuation.finish()
    }

    // MARK: - UploadNetworkTask
    public func response() async throws(SwiftNetworkingError) -> Response<Data> {

        if currentStatus == .cancelled {
            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

        transition(to: .running)

        switch result {
        case let .success(response):
            transition(to: .completed)
            progressContinuation.finish()
            statusContinuation.finish()
            return response
        case let .failure(error):
            transition(to: .failed)
            progressContinuation.finish()
            statusContinuation.finish()
            throw error
        }
    }

    // MARK: - Lifecycle
    private func transition(to newStatus: NetworkTaskStatus) {

        let didChange = statusLock.withLock { current -> Bool in
            switch current {
            case .cancelled, .completed, .failed:
                return false
            default:
                guard current != newStatus else { return false }
                current = newStatus
                return true
            }
        }

        if didChange {
            statusContinuation.yield(newStatus)
        }
    }
}
