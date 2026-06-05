
/// Declares a property in ``ConfigurationValues`` as a configuration entry.
///
/// Apply `@ConfigEntry` to a stored property in a `ConfigurationValues` extension to
/// automatically generate the key type and subscript accessors. The property's initial
/// value becomes the default:
///
/// ```swift
/// extension ConfigurationValues {
///     @ConfigEntry var timeout: Duration? = nil
/// }
/// ```
///
/// After declaring the entry, use ``ConfiguredClient/configuration(_:_:)`` to set it on
/// a client, or read it with the ``Config`` property wrapper inside a modifier.
///
/// - SeeAlso: ``ConfigurationValues``, ``Config``, ``PreferenceEntry``
@attached(accessor, names: named(get), named(set))
@attached(peer, names: prefixed(__ConfigEntryKey_))
public macro ConfigEntry() = #externalMacro(
    module: "SwiftNetworkingMacros",
    type: "ConfigEntryMacro"
)
