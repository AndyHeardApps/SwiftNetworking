
/// The ``RequestModifier`` that writes a value into ``ConfigurationValues`` scoped to this request.
///
/// Use ``Request/configuration(_:value:)-4yp50`` rather than constructing this directly.
@usableFromInline
struct ConfigurationWritingModifier {

    // MARK: - Properties
    @usableFromInline let setValue: (inout ConfigurationValues) -> Void

    // MARK: - Initializer
    @usableFromInline
    init<Key: ConfigurationKey>(
        _ key: Key.Type,
        _ value: Key.Value
    ) {
        self.setValue = { $0[key] = value }
    }

    @usableFromInline
    init<Value>(
        _ keyPath: WritableKeyPath<ConfigurationValues, Value>,
        _ value: Value
    ) {
        self.setValue = { $0[keyPath: keyPath] = value }
    }
}

// MARK: - Custom string convertible
extension ConfigurationWritingModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "ConfigurationWritingModifier(<closure>)"
    }
}

// MARK: - Request
extension ConfigurationWritingModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(content.node)
    }
}

// MARK: - Configuration writer
extension ConfigurationWritingModifier: ConfigurationWriter {

    @usableFromInline
    func modifyConfiguration(_ configuration: inout ConfigurationValues) {
        setValue(&configuration)
    }
}

// MARK: - Request extension
extension Request {

    /// Sets a per-request configuration value using a ``ConfigurationKey`` type.
    ///
    /// Configuration set on the request overrides the default set on the ``Client``.
    ///
    /// - Parameters:
    ///   - key: The ``ConfigurationKey`` type that identifies the value.
    ///   - value: The value to apply for this request.
    /// - Returns: A modified request with the configuration value set.
    ///
    /// - SeeAlso: ``configuration(_:value:)-3t4rl`` (key-path overload), ``ConfigurationValues``
    @inlinable
    public consuming func configuration<Key: ConfigurationKey>(
        _ key: Key.Type,
        value: Key.Value
    ) -> some Request<Output> {
        modifier(
            ConfigurationWritingModifier(
                key,
                value
            )
        )
    }

    /// Sets a per-request configuration value using a key path.
    ///
    /// Use this overload for ``ConfigurationValues`` properties declared with `@ConfigEntry`,
    /// which synthesise a `WritableKeyPath`:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("static-data")
    ///     .configuration(\.cachePolicy, value: .returnCacheDataElseLoad)
    /// ```
    ///
    /// - Parameters:
    ///   - keyPath: A writable key path into ``ConfigurationValues``.
    ///   - value: The value to write at that key path for this request.
    /// - Returns: A modified request with the configuration value set.
    ///
    /// - SeeAlso: ``configuration(_:value:)-4yp50`` (key-type overload), ``ConfigurationValues``
    @inlinable
    public consuming func configuration<Value>(
        _ keyPath: WritableKeyPath<ConfigurationValues, Value>,
        value: Value
    ) -> some Request<Output> {
        modifier(
            ConfigurationWritingModifier(
                keyPath,
                value
            )
        )
    }
}
