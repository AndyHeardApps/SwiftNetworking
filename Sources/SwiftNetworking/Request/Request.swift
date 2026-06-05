import Foundation

/// A composable, noncopyable HTTP request.
///
/// `Request` is the foundation of the SwiftNetworking DSL. Conform to it by
/// implementing a `body` property that composes simpler requests together, just
/// like SwiftUI views. The chain of modifiers in `body` describes everything about
/// the request — URL, method, headers, body, timeout, and how to decode the response.
///
/// ```swift
/// struct GetUser: Request {
///     let id: Int
///
///     var body: some Request<User> {
///         Endpoint()
///             .baseURL(#url("https://api.example.com"))
///             .path {
///                 "users"
///                 id
///             }
///             .method(.get)
///             .decode(User.self)
///     }
/// }
/// ```
///
/// ## Declaring the response type
///
/// Always annotate `body` with `some Request<YourType>` when the response decodes to a
/// specific type. This is **not compiler-enforced** — if you write `some Request` without
/// the generic parameter, the `Output` type is lost and the decoded value will not be
/// available at the call site:
///
/// ```swift
/// // Correct — Output flows through to Client.send(_:)
/// var body: some Request<User> {
///     Endpoint().decode(User.self)
/// }
///
/// // Wrong — Output is erased; Client.send(_:) returns Data instead of User
/// var body: some Request {
///     Endpoint().decode(User.self)
/// }
/// ```
///
/// The `Output` associated type is the decoded response type. It defaults to `Data`
/// if no `.decode(...)` modifier is applied.
///
/// Requests are noncopyable — `consuming` semantics prevent accidental reuse of a
/// request that has already been sent.
///
/// - SeeAlso: ``Endpoint``, ``Client/send(_:)``, ``RequestModifier``
public protocol Request<Output>: ~Copyable {

    // MARK: - Associated types

    /// The type produced by composing this request's modifiers.
    associatedtype Body: Request

    /// The decoded response content type.
    ///
    /// Defaults to `Data`. Override by applying a `.decode(...)` or `.decodeVoid()` modifier.
    associatedtype Output = Data

    /// The response modifier that decodes `Data` into ``Output``.
    associatedtype Decoder: ResponseModifier = DataResponse where Decoder.Input == Data, Decoder.Output == Output

    // MARK: - Properties

    /// The body of the request, composed from modifier chains.
    var body: Body { get }

    /// The response modifier that transforms the raw response data into ``Output``.
    var decoder: Decoder { get }
}

// MARK: - Decoder propagation
extension Request {

    /// Propagates the decoder from the composed body.
    ///
    /// The default implementation walks the body chain so that a `.decode(_:)` modifier applied
    /// anywhere in `body` is automatically visible at the top level.
    public var decoder: Body.Decoder {
        body.decoder
    }
}

// MARK: - Rendering
extension Request {

    @usableFromInline
    consuming func _render() -> RequestNode {

        switch consume self {
        case let primativeRequest as PrimativeRequest:
            return primativeRequest.storage
        case let configurationWriter as any (ConfigurationWriter & Request):
            var configuration = ConfigurationStorage.current
            configurationWriter.modifyConfiguration(&configuration)
            return ConfigurationStorage.withValue(configuration) {
                configurationWriter.body._render()
            }
        case let preferenceWriter as any (PreferenceWriter & Request):
            let sink = PreferenceStorage.current
            preferenceWriter.contributePreferences(to: &sink.values)
            return preferenceWriter.body._render()
        case let request:
            return request.body._render()
        }
    }
}
