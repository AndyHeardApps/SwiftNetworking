import Foundation

/// A typed key-value store that carries defaults flowing from ``Client`` down to each request.
///
/// `ConfigurationValues` holds settings such as the base URL, timeouts, and JSON codecs that
/// are set on the client and applied to every request unless overridden. Access individual
/// values through the ``ConfigurationKey``-typed subscript, or read them inside modifier
/// implementations using the ``Config`` property wrapper.
///
/// Modify configuration at the client level with ``Client/configuration(_:_:)`` or its
/// convenience wrappers (``Client/baseURL(_:)``, ``Client/timeout(_:)``, etc.). Override
/// per-request with ``Request/configuration(_:value:)-3t4rl``.
///
/// - SeeAlso: ``ConfigurationKey``, ``Config``, ``Client/configuration(_:_:)``
public struct ConfigurationValues: Sendable {

    // MARK: - Properties
    private var storage: [_Key : any Sendable]

    // MARK: - Initializer
    public init() {
        self.storage = [:]
    }
}

// MARK: - Custom string convertible
extension ConfigurationValues: CustomStringConvertible {
    
    public var description: String {

        let values = storage
            .map { key, value in
                "\(key.name): \(value)"
            }
            .joined(separator: "\n")
            .inset(by: 1)
        
        return """
        ConfigurationValues {
        \(values)
        }
        """
    }
}

// MARK: - Subscript
extension ConfigurationValues {
    
    /// Reads or writes a configuration value using a ``ConfigurationKey`` type.
    ///
    /// ```swift
    /// var config = ConfigurationValues()
    /// config[JSONDecoderKey.self] = myDecoder
    /// let decoder = config[JSONDecoderKey.self]
    /// ```
    ///
    /// Prefer the key-path–based DSL methods when accessing from outside this type.
    public subscript<Key: ConfigurationKey>(_ key: Key.Type) -> Key.Value {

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

// MARK: - Key
extension ConfigurationValues {

    private struct _Key: Hashable, Sendable {

        // MARK: Properties
        let id: ObjectIdentifier
        let name: String

        // MARK: Initializer
        init<Key: ConfigurationKey>(_ key: Key.Type) {
            self.id = ObjectIdentifier(key)
            self.name = String(describing: key)
        }
    }
}
