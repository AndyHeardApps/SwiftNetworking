import Foundation
import Synchronization

final class TransferMonitor: Sendable {

    // MARK: - Properties
    let progress: AsyncStream<TransferProgress>
    let status: AsyncStream<NetworkTaskStatus>

    private let progressContinuation: AsyncStream<TransferProgress>.Continuation
    private let statusContinuation: AsyncStream<NetworkTaskStatus>.Continuation
    private let cancelHook: Mutex<(@Sendable () -> Void)?>
    private let resumeHook: Mutex<(@Sendable () async -> Data?)?>
    private let forwarding: Mutex<[Task<Void, Never>]>

    // MARK: - Initializer
    init() {

        (progress, progressContinuation) = AsyncStream.makeStream()
        (status, statusContinuation) = AsyncStream.makeStream()
        cancelHook = Mutex(nil)
        resumeHook = Mutex(nil)
        forwarding = Mutex([])
    }

    // MARK: - Attaching
    func attach<Transfer: NetworkTask>(_ task: Transfer) {
        _attach(task)
    }

    func attach<Transfer: DownloadNetworkTask>(_ task: Transfer) {
        _attach(task)
        resumeHook.withLock { $0 = { await task.cancelProducingResumeData() } }
    }

    private func _attach<Transfer: NetworkTask>(_ task: Transfer) {

        cancelHook.withLock { $0 = { task.cancel() } }
        let progressContinuation = progressContinuation
        let statusContinuation = statusContinuation
        let progressTask = Task {
            for await value in task.progress {
                progressContinuation.yield(value)
            }
        }

        let statusTask = Task {
            for await value in task.status {
                statusContinuation.yield(value)
            }
        }

        forwarding.withLock { $0.append(progressTask); $0.append(statusTask) }
    }

    // MARK: - Cancelling / finishing
    func cancel() {
        cancelHook.withLock { $0 }?()
    }

    func cancelProducingResumeData() async -> Data? {

        guard let resume = resumeHook.withLock({ $0 }) else {
            return nil
        }

        return await resume()
    }

    func finish() {
        progressContinuation.finish()
        statusContinuation.finish()
    }

    func finishDraining() async {

        for task in forwarding.withLock({ $0 }) {
            await task.value
        }

        finish()
    }
}

// MARK: - Storage
enum TransferMonitorStorage {

    @TaskLocal static var current: TransferMonitor?

    static func withValue<R>(
        _ monitor: TransferMonitor,
        operation: () async -> R
    ) async -> R {
        await $current.withValue(
            monitor,
            operation: operation
        )
    }
}
