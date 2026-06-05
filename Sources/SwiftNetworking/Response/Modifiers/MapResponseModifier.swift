import Foundation

/// A ``ResponseModifier`` that applies a transform closure to the decoded content.
///
/// Use ``ResponseModifier/map(_:)`` rather than constructing this directly.
@usableFromInline
struct MapResponseModifier<Input, Output>: ResponseModifier {

    // MARK: - Properties
    @usableFromInline let transform: (Input) throws(SwiftNetworkingError) -> Output

    // MARK: - Initializer
    @usableFromInline
    init(_ transform: @escaping (Input) throws(SwiftNetworkingError) -> Output) {
        self.transform = transform
    }

    // MARK: - Modify
    @inlinable
    func modify(_ response: consuming Response<Input>) throws(SwiftNetworkingError) -> Response<Output> {
        try response.map(transform)
    }
}

// MARK: - Custom string convertible
extension MapResponseModifier: CustomStringConvertible {

    @usableFromInline
    var description: String {
        "MapResponseModifier(<closure>)"
    }
}

// MARK: - Response modifier extension
extension ResponseModifier {

    /// Transforms the decoded content using a closure.
    ///
    /// Chain this after any ``ResponseModifier`` to convert the output type. The transform
    /// can throw a ``SwiftNetworkingError`` to turn decoding failures into typed errors.
    ///
    /// ```swift
    /// Endpoint()
    ///     .baseURL(#url("https://api.example.com"))
    ///     .path("users")
    ///     .response(.data.decode([User].self).map { $0.sorted(by: { $0.name < $1.name }) })
    /// ```
    ///
    /// - Parameter transform: A closure that maps from `Output` to `NewOutput`.
    /// - Returns: A ``ResponseModifier`` whose output type is `NewOutput`.
    @inlinable
    public func map<NewOutput>(
        _ transform: @escaping (Output) throws(SwiftNetworkingError) -> NewOutput
    ) -> some ResponseModifier<Input, NewOutput> {
        modifier(MapResponseModifier(transform))
    }
}
