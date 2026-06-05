import Foundation
import Synchronization
import SwiftNetworking

/// A `DownloadNetworkTask` implementation returned by ``MockNetworkSession`` for download requests.
///
/// Returned indirectly via ``MockNetworkSession/downloadTask(for:)`` — you do not typically
/// interact with it directly in tests. Use ``MockDownloadResponse`` to configure what this task
/// returns when executed.
public final class MockDownloadNetworkTask: DownloadNetworkTask, @unchecked Sendable {

    // MARK: - Properties
    private let result: Result<Response<URL>, SwiftNetworkingError>
    private let resumeData: Data?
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
        result: Result<Response<URL>, SwiftNetworkingError>,
        resumeData: Data? = nil,
        holdUntilCancel: Bool = false
    ) {

        self.result = result
        self.resumeData = resumeData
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
        resumeHold()
        progressContinuation.finish()
        statusContinuation.finish()
    }

    // MARK: - DownloadNetworkTask
    public func response() async throws(SwiftNetworkingError) -> Response<URL> {

        if currentStatus == .cancelled {
            progressContinuation.finish()
            statusContinuation.finish()
            throw .transport(URLError(.cancelled))
        }

        transition(to: .running)

        if holdUntilCancel {
            await withCheckedContinuation { continuation in
                let resumeNow = hold.withLock { storage -> Bool in
                    guard currentStatus != .cancelled else { return true }
                    storage = continuation
                    return false
                }

                if resumeNow {
                    continuation.resume()
                }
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

    public func cancelProducingResumeData() async -> Data? {

        transition(to: .cancelled)
        resumeHold()
        progressContinuation.finish()
        statusContinuation.finish()
        return resumeData
    }

    // MARK: - Lifecycle
    private func resumeHold() {

        hold.withLock { storage in
            let continuation = storage
            storage = nil
            return continuation
        }?.resume()
    }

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
