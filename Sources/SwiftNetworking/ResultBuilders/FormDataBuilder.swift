
/// A result builder that composes ``FormData/Item`` values into a ``FormData`` payload.
///
/// Use this with the ``Request/body(boundary:_:)`` overload to construct multipart form data
/// using declarative DSL syntax instead of assembling arrays manually:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path("upload")
///     .body {
///         FormData.Item(name: "title", "Profile Photo")
///         FormData.Item(name: "photo", fileURL: photoURL, mimeType: .imageJPEG)
///     }
/// ```
///
/// - SeeAlso: ``FormData``, ``FormData/Item``, ``FormDataItemRepresentable``
@resultBuilder
public struct FormDataBuilder {
    
    public static func buildExpression(
        _ expression: some FormDataItemRepresentable
    ) -> [FormData.Item] {
        [FormData.Item(expression)]
    }
    
    public static func buildBlock(
        _ component: some FormDataItemRepresentable
    ) -> [FormData.Item] {
        [FormData.Item(component)]
    }
    
    public static func buildPartialBlock(
        first: [FormData.Item]
    ) -> [FormData.Item] {
        first
    }
    
    public static func buildPartialBlock(
        accumulated: [FormData.Item],
        next: [FormData.Item]
    ) -> [FormData.Item] {
        accumulated + next
    }
    
    public static func buildOptional(
        _ component: [FormData.Item]?
    ) -> [FormData.Item] {
        component ?? []
    }
        
    public static func buildEither(
        first: [FormData.Item]
    ) -> [FormData.Item] {
        first
    }
    
    public static func buildEither(
        second: [FormData.Item]
    ) -> [FormData.Item] {
        second
    }
    
    public static func buildArray(_ components: [FormData.Item]) -> [FormData.Item] {
        components.compactMap(\.self)
    }
    
    public static func buildArray(_ components: [[FormData.Item]]) -> [FormData.Item] {
        components.flatMap(\.self)
    }
    
    public static func buildFinalResult(_ component: [FormData.Item]) -> FormData {
        FormData(component)
    }
}
