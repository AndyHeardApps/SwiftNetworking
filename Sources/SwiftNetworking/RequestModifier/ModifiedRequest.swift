
/// A request that wraps another request and applies a ``RequestModifier``.
///
/// `ModifiedRequest` is the concrete type returned by ``Request/modifier(_:)`` and
/// by every DSL modifier method that builds on it. You never construct it directly.
/// The type parameter `Content` is the upstream request, and `Modifier` is the
/// transformation being applied.
///
/// - SeeAlso: ``RequestModifier``, ``Request/modifier(_:)``
@usableFromInline
struct ModifiedRequest<Content, Modifier>: Request
where Content: Request,
      Modifier: RequestModifier
{

    // MARK: - Properties

    @usableFromInline let content: Content
    @usableFromInline let modifier: Modifier

    // MARK: - Initializer

    @inlinable
    init(
        content: consuming Content,
        modifier: consuming Modifier
    ) {
        self.content = consume content
        self.modifier = consume modifier
    }

    @inlinable
    var body: some Request {

        modifier.body(
            RequestModifierContent(
                content._render()
            )
        )
    }

    @inlinable
    var decoder: Content.Decoder {
        content.decoder
    }
}

// MARK: - Configuration writer
extension ModifiedRequest: ConfigurationWriter where Modifier: ConfigurationWriter {

    @usableFromInline
    func modifyConfiguration(_ configuration: inout ConfigurationValues) {
        modifier.modifyConfiguration(&configuration)
    }
}

// MARK: - Preference writer
extension ModifiedRequest: PreferenceWriter where Modifier: PreferenceWriter {

    @usableFromInline
    func contributePreferences(to values: inout PreferenceValues) {
        modifier.contributePreferences(to: &values)
    }
}
