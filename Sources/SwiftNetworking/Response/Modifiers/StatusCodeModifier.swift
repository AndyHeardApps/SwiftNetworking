import Foundation

/// A ``ResponseModifier`` that throws when the response status code does not satisfy a predicate.
///
/// Use the ``ResponseModifier/assert(statusCode:)``, ``ResponseModifier/assertSuccess()``, or
/// ``ResponseModifier/assert(statusCodeIn:)`` convenience methods rather than constructing this directly.
@usableFromInline
struct StatusCodeModifier<Content>: ResponseModifier {

    // MARK: - Properties
    @usableFromInline let validate: (StatusCode) -> Bool

    // MARK: - Initializer
    @usableFromInline
    init(_ validate: @escaping (StatusCode) -> Bool) {
        self.validate = validate
    }

    // MARK: - Modify
    @inlinable
    func modify(_ response: consuming Response<Content>) throws(SwiftNetworkingError) -> Response<Content> {

        guard validate(response.statusCode) else {
            throw .unexpectedStatusCode(response.statusCode)
        }

        return response
    }
}

// MARK: - Custom string convertible
extension StatusCodeModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "StatusCodeModifier(<closure>)"
    }
}

// MARK: - Response modifier extension
extension ResponseModifier {

    /// Throws unless the response status code matches one of the given values.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("users")
    ///     .method(.post)
    ///     .response(.data.assert(statusCode: .created).decode(User.self))
    /// ```
    ///
    /// - Parameter statusCode: One or more acceptable status codes.
    /// - Returns: A modifier that passes through or throws ``SwiftNetworkingError/unexpectedStatusCode(_:)``.
    @inlinable
    public func assert(
        statusCode: StatusCode...
    ) -> some ResponseModifier<Input, Output> {
        let acceptedStatusCodes = Set(statusCode)
        return modifier(StatusCodeModifier { acceptedStatusCodes.contains($0) })
    }

    /// Throws unless the response status code is in the 2xx success range.
    ///
    /// This is the most common status-code assertion. Use it to fail fast on error responses
    /// before decoding the body:
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path {
    ///         "users"
    ///         userID
    ///     }
    ///     .response(.data.assertSuccess().decode(User.self))
    /// ```
    ///
    /// - Returns: A modifier that passes through or throws ``SwiftNetworkingError/unexpectedStatusCode(_:)``.
    ///
    /// - SeeAlso: ``assert(statusCode:)``, ``assert(statusCodeIn:)``
    @inlinable
    public func assertSuccess() -> some ResponseModifier<Input, Output> {
        modifier(StatusCodeModifier(\.isSuccess))
    }

    /// Throws unless the response status code falls within the given range.
    ///
    /// Use this when you need to accept a continuous range beyond the standard success band:
    ///
    /// ```swift
    /// .response(.data.assert(statusCodeIn: 200..<300))
    /// ```
    ///
    /// - Parameter range: An integer range that the raw status code value must fall within.
    /// - Returns: A modifier that passes through or throws ``SwiftNetworkingError/unexpectedStatusCode(_:)``.
    @inlinable
    public func assert(
        statusCodeIn range: some RangeExpression<Int>
    ) -> some ResponseModifier<Input, Output> {
        modifier(StatusCodeModifier { range.contains($0.rawValue) })
    }
}
