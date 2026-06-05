/// The lifecycle state of a ``NetworkTask``.
///
/// Observe changes via ``NetworkTask/status`` or read the current value with
/// ``NetworkTask/currentStatus``.
public enum NetworkTaskStatus: Sendable, Hashable {

    // MARK: - Cases

    /// The task has been created but not yet started.
    case created

    /// The task is actively transferring data.
    case running

    /// The task has been paused and can be resumed.
    case suspended

    /// The task was cancelled before completing.
    case cancelled

    /// The task completed successfully.
    case completed

    /// The task ended with an error.
    case failed
}
