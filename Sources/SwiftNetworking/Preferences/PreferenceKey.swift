import Foundation

/// A type used as a key for storing and retrieving values in ``PreferenceValues``.
///
/// Each key is identified by its Swift type. The `@PreferenceEntry` macro synthesises a
/// conformance and adds a typed property on ``PreferenceValues``:
///
/// ```swift
/// extension PreferenceValues {
///     @PreferenceEntry
///     var analyticsTag: String? = nil
/// }
/// ```
///
/// The `reduce` method controls how multiple contributions to the same key are combined.
/// The default implementation takes the last written value; override it to merge or accumulate.
///
/// - SeeAlso: ``PreferenceValues``, ``Request/preference(_:value:)-2wjcp``
public protocol PreferenceKey {

    // MARK: - Associated types

    /// The type of value stored under this key. Must be `Sendable`.
    associatedtype Value: Sendable

    // MARK: - Static properties

    /// The value used when no preference has been set for this key.
    static var defaultValue: Self.Value { get }

    // MARK: - Combining

    /// Combines the current value with a new contribution.
    ///
    /// Called when multiple modifiers in a chain write to the same key. The default
    /// implementation replaces the current value with `nextValue()`.
    ///
    /// - Parameters:
    ///   - value: The accumulated value so far; update it in-place.
    ///   - nextValue: A closure that produces the incoming contribution.
    static func reduce(value: inout Self.Value, nextValue: () -> Self.Value)
}

// MARK: - Default reduce
extension PreferenceKey {

    public static func reduce(value: inout Self.Value, nextValue: () -> Self.Value) {
        value = nextValue()
    }
}
