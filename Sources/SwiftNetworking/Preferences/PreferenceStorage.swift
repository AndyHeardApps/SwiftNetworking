import Foundation

@usableFromInline
final class PreferenceSink: @unchecked Sendable {

    // MARK: - Properties
    @usableFromInline var values = PreferenceValues()

    // MARK: - Initializer
    @usableFromInline
    init() {}
}

@usableFromInline
enum PreferenceStorage {

    // MARK: - Static properties
    @usableFromInline @TaskLocal
    static var current = PreferenceSink()

    // Wrapper so @inlinable callers can set the task-local without referencing $current directly.
    @usableFromInline
    static func withValue<R>(
        _ sink: PreferenceSink,
        operation: () -> R
    ) -> R {
        $current.withValue(
            sink,
            operation: operation
        )
    }
}

@usableFromInline
protocol PreferenceWriter {

    // MARK: - Functions
    func contributePreferences(to values: inout PreferenceValues)
}
