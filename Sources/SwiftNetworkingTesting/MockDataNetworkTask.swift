import Foundation
import Synchronization
import SwiftNetworking

/// A `DataNetworkTask` implementation returned by ``MockNetworkSession`` for data requests.
///
/// Returned indirectly via ``MockNetworkSession/dataTask(for:)`` — you do not typically
/// interact with it directly in tests. Use ``MockNetworkSession/requests`` and the assertion
/// helpers instead.
public final class MockDataNetworkTask: DataNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let result: Result<Response<Data>, SwiftNetworkingError>
    private let progressScript: [TransferProgress]
    private let holdUntilCancel: Bool

    private let progressContinuation: AsyncStream<TransferProgress>.Continuation
    private let statusContinuation: AsyncStream<NetworkTaskStatus>.Continuation

    private let statusLock: Mutex<NetworkTaskStatus>
    private let hold: Mutex<CheckedContinuation<Void, Never>?>

    public let progress: AsyncStream<TransferProgress>
    public let status: AsyncStream<NetworkTaskStatus>

    public var currentStatus: NetworkTaskStatus {
        statusLock.withLock { $0 }
    }

    // MARK: - Initializer
    init(
        result: Result<Response<Data>, SwiftNetworkingError>,
        progressScript: [TransferProgress] = [],
        holdUntilCancel: Bool = false
    ) {

        self.result = result
        self.progressScript = progressScript
        self.holdUntilCancel = holdUntilCancel
        (progress, progressContinuation) = AsyncStream.makeStream()
        (status, statusContinuation) = AsyncStream.makeStream()
        statusLock = Mutex(.created)
        hold = Mutex(nil)
        statusContinuation.yield(.created)
    }

    // MARK: - NetworkTask
    public func resume() {
        transition(to: .running)
    }

    public func cancel() {

        transition(to: .cancelled)
        hold.withLock { storage in
            let continuation = storage
            storage = nil
            return continuation
        }?.resume()
        progressContinuation.finish()
        statusContinuation.finish()
    }

    // MARK: - DataNetworkTask
    public func response() async throws(SwiftNetworkingError) -> Response<Data> {

        if currentStatus == .cancelled {
            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

        transition(to: .running)

        for snapshot in progressScript {
            progressContinuation.yield(snapshot)
        }

        if holdUntilCancel {
            await withTaskCancellationHandler {
                await withCheckedContinuation { continuation in
                    let resumeNow = hold.withLock { storage -> Bool in
                        guard currentStatus != .cancelled, !Task.isCancelled else { return true }
                        storage = continuation
                        return false
                    }

                    if resumeNow {
                        continuation.resume()
                    }
                }
            } onCancel: {
                hold.withLock { storage in
                    let continuation = storage
                    storage = nil
                    return continuation
                }?.resume()
            }

            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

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
