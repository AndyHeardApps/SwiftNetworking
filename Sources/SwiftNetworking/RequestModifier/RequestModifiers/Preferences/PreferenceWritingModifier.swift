
/// The ``RequestModifier`` that writes a value into ``PreferenceValues`` for this request.
///
/// Use ``Request/preference(_:value:)-6m37z`` rather than constructing this directly.
@usableFromInline
struct PreferenceWritingModifier {

    // MARK: - Properties
    @usableFromInline let write: (inout PreferenceValues) -> Void

    // MARK: - Initializer
    @usableFromInline
    init<Key: PreferenceKey>(
        _ key: Key.Type,
        _ value: Key.Value
    ) {
        self.write = { $0.merge(key, value) }
    }

    @usableFromInline
    init<Value>(
        _ keyPath: WritableKeyPath<PreferenceValues, Value>,
        _ value: Value
    ) {
        self.write = { $0[keyPath: keyPath] = value }
    }
}

// MARK: - Custom string convertible
extension PreferenceWritingModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "PreferenceWritingModifier(<closure>)"
    }
}

// MARK: - Request
extension PreferenceWritingModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {
        PrimativeRequest(content.node)
    }
}

// MARK: - Preference writer
extension PreferenceWritingModifier: PreferenceWriter {

    @usableFromInline
    func contributePreferences(to values: inout PreferenceValues) {
        write(&values)
    }
}

// MARK: - Request extension
extension Request {

    /// Sets a preference value for this request using a ``PreferenceKey`` type.
    ///
    /// Preferences are per-request settings that travel from the request definition up to
    /// client-side interceptors at execution time. Unlike ``configuration(_:value:)-4yp50``,
    /// which flows from client down to the request, preferences propagate in the opposite
    /// direction — from the request up to the client.
    ///
    /// - Parameters:
    ///   - key: The ``PreferenceKey`` type that identifies the preference.
    ///   - value: The value to set for this request.
    /// - Returns: A modified request with the preference applied.
    ///
    /// - SeeAlso: ``preference(_:value:)-2wjcp`` (key-path overload), ``PreferenceValues``
    @inlinable
    public consuming func preference<Key: PreferenceKey>(
        _ key: Key.Type,
        value: Key.Value
    ) -> some Request<Output> {
        modifier(
            PreferenceWritingModifier(
                key,
                value
            )
        )
    }

    /// Sets a preference value for this request using a key path.
    ///
    /// Use this overload for ``PreferenceValues`` properties declared with `@PreferenceEntry`,
    /// which synthesise a `WritableKeyPath`:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("private")
    ///     .preference(\.requestAuthentication, value: myAuthentication)
    /// ```
    ///
    /// - Parameters:
    ///   - keyPath: A writable key path into ``PreferenceValues``.
    ///   - value: The value to write at that key path.
    /// - Returns: A modified request with the preference applied.
    ///
    /// - SeeAlso: ``preference(_:value:)-6m37z`` (key-type overload), ``PreferenceValues``
    @inlinable
    public consuming func preference<Value>(
        _ keyPath: WritableKeyPath<PreferenceValues, Value>,
        value: Value
    ) -> some Request<Output> {
        modifier(
            PreferenceWritingModifier(
                keyPath,
                value
            )
        )
    }
}
