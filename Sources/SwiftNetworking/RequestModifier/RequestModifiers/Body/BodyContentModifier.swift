import Foundation

/// The ``RequestModifier`` that attaches serialised body data and sets the `Content-Type` header.
///
/// Use the ``Request/body(_:)-83g4n`` family of overloads rather than constructing this directly.
@usableFromInline
struct _RequestBodyModifier<Content: BodyContent> {

    // MARK: - Properties
    @usableFromInline let bodyContent: Content

    // MARK: - Initializers

    @usableFromInline
    init(_ bodyContent: Content) {
        self.bodyContent = bodyContent
    }

    init<Body: Encodable>(_ encodable: Body)
    where Content == EncodableJSON<Body>
    {
        self.bodyContent = EncodableJSON(encodable)
    }

    init(_ dictionary: [String : Any])
    where Content == JSON<[String : Any]>
    {
        self.bodyContent = JSON(dictionary)
    }

    init(_ array: [Any])
    where Content == JSON<[Any]>
    {
        self.bodyContent = JSON(array)
    }
}

// MARK: - Custom string convertible
extension _RequestBodyModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "BodyModifier(\(String(describing: bodyContent)))"
    }
}

// MARK: - Request
extension _RequestBodyModifier: RequestModifier {

    @usableFromInline
    borrowing func body(_ content: consuming Input) -> some Request {

        let bodyContent = bodyContent

        return PrimativeRequest(
            .body(
                .headers(
                    content.node,
                    [.contentType: bodyContent.contentType]
                ),
                { () throws(SwiftNetworkingError) in
                    try bodyContent.body()
                }
            )
        )
    }
}

// MARK: - Request extension
extension Request {

    // MARK: - BodyContent

    /// Attaches a custom ``BodyContent`` value as the request body.
    ///
    /// The `Content-Type` header is set automatically from `body.contentType`. Use this
    /// overload when you have a pre-built ``BodyContent`` value such as ``FormData`` or a
    /// custom type:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("auth/token")
    ///     .method(.post)
    ///     .body(FormURLEncoded(["grant_type": "client_credentials"]))
    /// ```
    ///
    /// - Parameter body: The body content to attach.
    /// - Returns: A modified request with the body and `Content-Type` set.
    ///
    /// - SeeAlso: ``BodyContent``, ``FormData``, ``FormURLEncoded``
    @inlinable
    public consuming func body(_ body: some BodyContent) -> some Request<Output> {
        modifier(_RequestBodyModifier(body))
    }

    /// Attaches a ``BodyContent`` value produced by a builder closure.
    ///
    /// Identical to ``body(_:)-83g4n`` but defers construction until the modifier is applied.
    ///
    /// - Parameter body: A closure that returns the body content.
    /// - Returns: A modified request with the body and `Content-Type` set.
    @inlinable
    @_disfavoredOverload
    public consuming func body(_ body: () -> some BodyContent) -> some Request<Output> {
        modifier(_RequestBodyModifier(body()))
    }

    // MARK: - JSON (Encodable)

    /// Encodes an `Encodable` value as a JSON body.
    ///
    /// Uses the ``ConfigurationValues/jsonEncoder`` configured on the client.
    /// Sets `Content-Type: application/json` automatically.
    ///
    /// ```swift
    /// struct NewUser: Encodable {
    ///     let name: String
    ///     let email: String
    /// }
    ///
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("users")
    ///     .method(.post)
    ///     .body(NewUser(name: "Alice", email: "alice@example.com"))
    /// ```
    ///
    /// - Parameter body: An `Encodable` value to serialise as JSON.
    /// - Returns: A modified request with a JSON body and `Content-Type: application/json`.
    public consuming func body(_ body: some Encodable) -> some Request<Output> {
        modifier(_RequestBodyModifier(body))
    }

    /// Encodes an `Encodable` value produced by a closure as a JSON body.
    ///
    /// Builder-closure form of ``body(_:)-5s4qc``. Useful when the value is computed
    /// at the call site:
    ///
    /// - Parameter body: A closure that returns an `Encodable` value to serialise as JSON.
    /// - Returns: A modified request with a JSON body and `Content-Type: application/json`.
    @_disfavoredOverload
    public consuming func body(_ body: () -> some Encodable) -> some Request<Output> {
        modifier(_RequestBodyModifier(body()))
    }

    /// Serialises a `[String: Any]` dictionary as a JSON body.
    ///
    /// Prefer the ``body(_:)-5s4qc`` `Encodable` overload when you have a typed model.
    /// Use this overload for dynamic JSON payloads where the shape is not known at compile time.
    ///
    /// - Parameter dictionary: A JSON-compatible dictionary to serialise.
    /// - Returns: A modified request with a JSON body and `Content-Type: application/json`.
    ///
    /// - Important: The dictionary must pass `JSONSerialization.isValidJSONObject(_:)`;
    ///   otherwise a ``SwiftNetworkingError`` is thrown at request-render time.
    public consuming func body(_ dictionary: [String : Any]) -> some Request<Output> {
        modifier(_RequestBodyModifier(dictionary))
    }

    /// Serialises a `[String: Any]` dictionary produced by a closure as a JSON body.
    ///
    /// Builder-closure form of ``body(_:)-8c5sy``.
    ///
    /// - Parameter dictionary: A closure returning a JSON-compatible dictionary.
    /// - Returns: A modified request with a JSON body and `Content-Type: application/json`.
    @_disfavoredOverload
    public consuming func body(_ dictionary: () -> [String : Any]) -> some Request<Output> {
        modifier(_RequestBodyModifier(dictionary()))
    }

    /// Serialises a `[Any]` array as a JSON body.
    ///
    /// Prefer the typed ``body(_:)-5s4qc`` `Encodable` overload when possible. Use this for
    /// dynamic JSON arrays where element types are not known at compile time.
    ///
    /// - Parameter array: A JSON-compatible array to serialise.
    /// - Returns: A modified request with a JSON body and `Content-Type: application/json`.
    ///
    /// - Important: The array must pass `JSONSerialization.isValidJSONObject(_:)`;
    ///   otherwise a ``SwiftNetworkingError`` is thrown at request-render time.
    public consuming func body(_ array: [Any]) -> some Request<Output> {
        modifier(_RequestBodyModifier(array))
    }

    /// Serialises a `[Any]` array produced by a closure as a JSON body.
    ///
    /// Builder-closure form of ``body(_:)-8w0d3``.
    ///
    /// - Parameter array: A closure returning a JSON-compatible array.
    /// - Returns: A modified request with a JSON body and `Content-Type: application/json`.
    @_disfavoredOverload
    public consuming func body(_ array: () -> [Any]) -> some Request<Output> {
        modifier(_RequestBodyModifier(array()))
    }

    // MARK: - Multipart form data

    /// Attaches a pre-built ``FormData`` value as a `multipart/form-data` body.
    ///
    /// The `Content-Type` header includes the boundary from the `FormData` value.
    /// Prefer the ``body(boundary:_:)-8i3kl`` builder overload when constructing
    /// form parts inline.
    ///
    /// - Parameter formData: The multipart form data to attach.
    /// - Returns: A modified request with a `multipart/form-data` body.
    ///
    /// - SeeAlso: ``FormData``, ``FormData/Item``
    @inlinable
    public consuming func body(_ formData: FormData) -> some Request<Output> {
        modifier(_RequestBodyModifier(formData))
    }

    /// Builds a `multipart/form-data` body from a ``FormDataBuilder`` closure.
    ///
    /// Each `FormData.Item` returned by the builder becomes one multipart part.
    /// A random boundary is generated unless `boundary` is specified explicitly.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("profile")
    ///     .method(.patch)
    ///     .body {
    ///         FormData.Item(name: "username", "alice")
    ///         FormData.Item(name: "bio", "Swift developer")
    ///     }
    /// ```
    ///
    /// - Parameters:
    ///   - boundary: The MIME boundary string. A random value is used when omitted.
    ///   - formData: A result builder that produces the form items.
    /// - Returns: A modified request with a `multipart/form-data` body.
    ///
    /// - SeeAlso: ``FormData``, ``FormData/Item``
    @inlinable
    public consuming func body(
        boundary: String = FormData.randomBoundary(),
        @FormDataBuilder _ formData: () -> FormData
    ) -> some Request<Output> {
        modifier(_RequestBodyModifier(formData().withBoundary(boundary)))
    }

    /// Builds a `multipart/form-data` body from an array of ``FormData/Item`` values.
    ///
    /// Use this overload when you have a dynamically constructed array of parts rather
    /// than a static ``FormDataBuilder`` closure.
    ///
    /// - Parameters:
    ///   - boundary: The MIME boundary string. A random value is used when omitted.
    ///   - formData: The ordered form-data parts to include.
    /// - Returns: A modified request with a `multipart/form-data` body.
    @inlinable
    public consuming func body(
        boundary: String = FormData.randomBoundary(),
        _ formData: [FormData.Item]
    ) -> some Request<Output> {
        modifier(
            _RequestBodyModifier(
                FormData(
                    formData,
                    boundary: boundary
                )
            )
        )
    }

    // MARK: - Form URL encoded

    /// Attaches a pre-built ``FormURLEncoded`` value as an `application/x-www-form-urlencoded` body.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("auth/token")
    ///     .method(.post)
    ///     .body(FormURLEncoded(["grant_type": "client_credentials", "scope": "read"]))
    /// ```
    ///
    /// - Parameter formURLEncoded: The URL-encoded form data to attach.
    /// - Returns: A modified request with an `application/x-www-form-urlencoded` body.
    ///
    /// - SeeAlso: ``FormURLEncoded``, ``body(formURLEncoded:)``
    @inlinable
    public consuming func body(
        _ formURLEncoded: FormURLEncoded
    ) -> some Request<Output> {
        modifier(_RequestBodyModifier(formURLEncoded))
    }

    /// Attaches a ``Query`` value as an `application/x-www-form-urlencoded` body.
    ///
    /// Wraps the query in ``FormURLEncoded`` for you. Use this as a shorthand when
    /// you already have a ``Query`` value or prefer building from ``Query/Item`` helpers:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("auth/token")
    ///     .method(.post)
    ///     .body(formURLEncoded: Query {
    ///         Query.Item.string(key: "grant_type", value: "authorization_code")
    ///         Query.Item.string(key: "code", value: authCode)
    ///     })
    /// ```
    ///
    /// - Parameter formURLEncoded: The query items to URL-encode into the body.
    /// - Returns: A modified request with an `application/x-www-form-urlencoded` body.
    ///
    /// - SeeAlso: ``FormURLEncoded``, ``body(_:)-88kl1``
    public consuming func body(
        formURLEncoded: Query
    ) -> some Request<Output> {
        modifier(_RequestBodyModifier(FormURLEncoded(formURLEncoded)))
    }
}
