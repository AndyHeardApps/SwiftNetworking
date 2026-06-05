import Foundation

/// The concrete type produced by chaining two ``ResponseModifier`` values together.
///
/// Created automatically by ``ResponseModifier/modifier(_:)``; you do not construct this directly.
@usableFromInline
struct ModifiedResponse<Content: ResponseModifier, Modifier: ResponseModifier>: ResponseModifier
where Content.Output == Modifier.Input {

    // MARK: - Properties
    @usableFromInline let content: Content
    @usableFromInline let modifier: Modifier

    // MARK: - Initializer
    @usableFromInline
    init(
        content: Content,
        modifier: Modifier
    ) {
        self.content = content
        self.modifier = modifier
    }

    // MARK: - Modify
    @inlinable
    func modify(_ response: consuming Response<Content.Input>) throws(SwiftNetworkingError) -> Response<Modifier.Output> {
        try modifier.modify(content.modify(response))
    }
}

// MARK: - Custom string convertible
extension ModifiedResponse: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "\(content) → \(modifier)"
    }
}

// MARK: - Composition
extension ResponseModifier {

    @inlinable
    func modifier<Modifier: ResponseModifier>(
        _ modifier: Modifier
    ) -> some ResponseModifier<Input, Modifier.Output>
    where Modifier.Input == Output {

        ModifiedResponse(
            content: self,
            modifier: modifier
        )
    }
}
