
/// A concrete, leaf-level ``Request`` that serves as the starting point for modifier chains.
///
/// `Endpoint` represents a raw HTTP endpoint with no pre-set attributes. Apply modifiers
/// to describe the full request:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path {
///         "users"
///         userId
///     }
///     .method(.get)
///     .decode(User.self)
/// ```
///
/// Passing a `BaseURL` to the initialiser is a shorthand for calling `Endpoint().baseURL(url)`:
///
/// ```swift
/// Endpoint(#url("https://api.example.com"))
///     .path("users")
/// ```
///
/// - SeeAlso: ``Request``, ``Request/baseURL(_:)``
public struct Endpoint {

    // MARK: - Properties
    private let baseURL: BaseURL?

    // MARK: - Initializer

    /// Creates an endpoint, optionally setting an initial base URL.
    ///
    /// - Parameter baseURL: An optional base URL. Pass `nil` (the default) if the base URL
    ///   is inherited from the ``Client`` or set later with ``Request/baseURL(_:)``.
    public init(_ baseURL: BaseURL? = nil) {
        self.baseURL = baseURL
    }
}

// MARK: - Custom string convertible
extension Endpoint: CustomStringConvertible {

    /// A debug description including the base URL if one is set.
    public var description: String {
        "Endpoint(\(baseURL?.description ?? "nil"))"
    }
}

// MARK: - Request
extension Endpoint: Request {

    public var body: some Request {
        PrimativeRequest(
            .baseURL(nil, baseURL)
        )
    }

    public var decoder: DataResponse {
        DataResponse()
    }
}
