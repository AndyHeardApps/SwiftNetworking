
/// Declares a property in ``PreferenceValues`` as a preference entry.
///
/// Apply `@PreferenceEntry` to a stored property in a `PreferenceValues` extension to
/// automatically generate the key type and subscript accessors. The property's initial
/// value becomes the default:
///
/// ```swift
/// extension PreferenceValues {
///     @PreferenceEntry var requestAuthentication: RequestAuthentication? = nil
/// }
/// ```
///
/// After declaring the entry, write the preference from a request using the
/// ``Request/preference(_:value:)`` modifier and read it client-side via the
/// ``PreferenceValues`` subscript.
///
/// - SeeAlso: ``PreferenceValues``, ``ConfigEntry``
@attached(accessor, names: named(get), named(set))
@attached(peer, names: prefixed(__PreferenceEntryKey_))
public macro PreferenceEntry() = #externalMacro(
    module: "SwiftNetworkingMacros",
    type: "PreferenceEntryMacro"
)
