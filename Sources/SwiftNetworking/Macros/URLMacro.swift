
/// Creates a ``BaseURL`` from a compile-time validated URL string literal.
///
/// Use `#url` wherever a ``BaseURL`` is required instead of `URL(string: "...")!`, which
/// crashes at runtime if the string is invalid. The macro rejects malformed URLs at
/// compile time:
///
/// ```swift
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path("users")
/// ```
///
/// The string argument must be a static literal — it cannot be a variable or expression.
///
/// - SeeAlso: ``BaseURL``
@freestanding(expression)
public macro url(_ string: StaticString) -> BaseURL = #externalMacro(
    module: "SwiftNetworkingMacros",
    type: "URLMacro"
)
