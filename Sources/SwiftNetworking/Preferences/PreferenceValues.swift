import Foundation

/// A typed key-value store carrying per-request preferences from the request up to the ``Client``.
///
/// `PreferenceValues` is the counterpart to ``ConfigurationValues``. Where configuration flows
/// from the client *down* to the request, preferences flow *up* from the request to client-side
/// interceptors. A ``PreferenceKey`` defines the value type and how multiple contributions are
/// combined.
///
/// Preferences are typically set via ``Request/preference(_:value:)-2wjcp`` and read by
/// ``ClientModifier`` implementations that look for them in the prepared request's preference bag.
///
/// - SeeAlso: ``PreferenceKey``, ``Request/preference(_:value:)-2wjcp``
public struct PreferenceValues: Sendable {

    // MARK: - Properties
    private var storage: [_Key : any Sendable]

    // MARK: - Initializer
    public init() {
        self.storage = [:]
    }
}

// MARK: - Custom string convertible
extension PreferenceValues: CustomStringConvertible {

    public var description: String {

        let values = storage
            .map { key, value in
                "\(key.name): \(value)"
            }
            .joined(separator: "\n")
            .inset(by: 1)

        return """
        PreferenceValues {
        \(values)
        }
        """
    }
}

// MARK: - Subscript
extension PreferenceValues {

    /// Reads or writes a preference value using a ``PreferenceKey`` type.
    public subscript<Key: PreferenceKey>(_ key: Key.Type) -> Key.Value {

        _read {
            guard let value = storage[_Key(key)] as? Key.Value else {
                yield Key.defaultValue
                return
            }

            yield value
        }

        mutating set {
            storage[_Key(key)] = newValue
        }
    }
}

// MARK: - Combining
extension PreferenceValues {

    mutating func merge<Key: PreferenceKey>(
        _ key: Key.Type,
        _ next: Key.Value
    ) {

        var current = self[key]
        Key.reduce(
            value: &current,
            nextValue: { next }
        )
        self[key] = current
    }
}

// MARK: - Key
extension PreferenceValues {

    private struct _Key: Hashable, Sendable {

        // MARK: Properties
        let id: ObjectIdentifier
        let name: String

        // MARK: Initializer
        init<Key: PreferenceKey>(_ key: Key.Type) {
            self.id = ObjectIdentifier(key)
            self.name = String(describing: key)
        }
    }
}
