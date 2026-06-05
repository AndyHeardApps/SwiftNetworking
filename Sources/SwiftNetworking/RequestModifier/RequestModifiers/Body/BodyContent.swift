import Foundation

/// A value that provides serialised `Data` for an HTTP request body and declares its `Content-Type`.
///
/// Implement this protocol to create reusable body encodings. The library ships built-in
/// conformances — ``FormData``, ``FormURLEncoded``, and JSON wrappers used by the
/// ``Request/body(_:)-5s4qc`` overloads — and you can add your own for custom formats.
///
/// Pass a conforming value to ``Request/body(_:)-83g4n`` to attach it to a request:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path("auth/token")
///     .method(.post)
///     .body(FormURLEncoded(["grant_type": "client_credentials"]))
/// ```
///
/// Apply post-processing transformations using ``modifier(_:)``.
///
/// - SeeAlso: ``FormData``, ``FormURLEncoded``, ``BodyModifier``
public protocol BodyContent {

    // MARK: - Properties

    /// The MIME type written into the `Content-Type` request header.
    var contentType: ContentType { get }

    // MARK: - Functions

    /// Serialises this body to bytes.
    ///
    /// - Returns: The encoded body data, or `nil` to send a request with no body.
    /// - Throws: ``SwiftNetworkingError`` if encoding fails.
    consuming func body() throws(SwiftNetworkingError) -> Data?
}

// MARK: - BodyContent modifier chaining
extension BodyContent {
    
    /// Chains a ``BodyModifier`` onto this body content.
    ///
    /// Use this to compose post-processing transformations such as compression or encryption
    /// on top of any ``BodyContent`` value. Multiple modifiers can be chained:
    ///
    /// - Parameter modifier: The ``BodyModifier`` to apply after this body is serialised.
    /// - Returns: A modified body that pipes its data through `modifier`.
    ///
    /// - SeeAlso: ``BodyModifier``
    public consuming func modifier<Modifier: BodyModifier>(
        _ modifier: consuming Modifier
    ) -> some BodyContent {

        ModifiedBody(
            content: consume self,
            modifier: consume modifier
        )
    }
}
