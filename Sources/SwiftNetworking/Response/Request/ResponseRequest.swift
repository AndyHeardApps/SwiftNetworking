import Foundation

/// The concrete ``Request`` type that pairs a request with a ``ResponseModifier``.
///
/// Created by ``Request/response(_:)``; you do not construct this directly.
@usableFromInline
struct ResponseRequest<Content: Request, Decoder: ResponseModifier> where Decoder.Input == Data {

    // MARK: - Properties
    @usableFromInline let content: Content
    @usableFromInline let responseDecoder: Decoder

    // MARK: - Initializer
    @usableFromInline
    init(
        content: Content,
        responseDecoder: Decoder
    ) {
        self.content = content
        self.responseDecoder = responseDecoder
    }
}

// MARK: - Request
extension ResponseRequest: Request {

    @usableFromInline
    var body: Content {
        content
    }

    @usableFromInline
    var decoder: Decoder {
        responseDecoder
    }
}

// MARK: - Request extension
extension Request {

    /// Attaches a ``ResponseModifier`` chain to this request.
    ///
    /// Use this when you want to compose response transformations explicitly — for instance,
    /// chaining status-code assertions, decoding, and value mapping in one expression:
    ///
    /// ```swift
    /// var body: some Request<User> {
    ///     Endpoint()
    ///         .baseURL(#url("https://api.example.com"))
    ///         .path {
    ///             "users"
    ///             userID
    ///         }
    ///         .response(
    ///             .data
    ///                 .assertSuccess()
    ///                 .decode(User.self)
    ///         )
    /// }
    /// ```
    ///
    /// For the common case of JSON decoding, the convenience shortcut ``decode(_:)`` is
    /// equivalent to `.response(.data.decode(_:))`.
    ///
    /// - Parameter decoder: A ``ResponseModifier`` whose `Input` is `Data`.
    /// - Returns: A modified request whose output type matches the modifier's `Output`.
    ///
    /// - SeeAlso: ``decode(_:)``, ``DataResponse/data``, ``ResponseModifier``
    @inlinable
    public consuming func response<Decoder: ResponseModifier>(
        _ decoder: Decoder
    ) -> some Request<Decoder.Output> where Decoder.Input == Data {

        ResponseRequest(
            content: self,
            responseDecoder: decoder
        )
    }
}
