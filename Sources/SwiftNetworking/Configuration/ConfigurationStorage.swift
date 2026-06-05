@usableFromInline
enum ConfigurationStorage {

    // MARK: - Static properties
    @usableFromInline @TaskLocal
    static var current: ConfigurationValues = .init()

    // Wrapper so @inlinable callers can set the task-local without referencing $current directly.
    @usableFromInline
    static func withValue<R>(
        _ configuration: ConfigurationValues,
        operation: () -> R
    ) -> R {
        $current.withValue(
            configuration,
            operation: operation
        )
    }
}
