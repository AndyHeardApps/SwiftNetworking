import Foundation

/// Governs how the session handles HTTP redirect responses (3xx).
///
/// Apply at the client level with ``Client/redirects(_:)`` or per-request with
/// ``Request/redirects(_:)``. The default behaviour (no policy set) follows redirects automatically.
///
/// - SeeAlso: ``Client/redirects(_:)``, ``Request/redirects(_:)``
public struct RedirectPolicy: Sendable {

    // MARK: - Properties
    let behavior: Behavior

    // MARK: - Initializer
    init(_ behavior: Behavior) {
        self.behavior = behavior
    }

    // MARK: - Factories

    /// Follows all redirects automatically (the default session behaviour).
    public static let follow = RedirectPolicy(.follow)

    /// Never follows any redirect; the 3xx response is returned as-is.
    ///
    /// Use this when you need to inspect the `Location` header or handle redirects manually.
    public static let dontFollow = RedirectPolicy(.dontFollow)

    /// Calls a closure for each redirect to decide whether to follow it.
    ///
    /// - Parameter decide: Receives the redirect response and the proposed new URL.
    ///   Return `true` to follow, `false` to stop and return the redirect response.
    public static func custom(
        _ decide: @escaping @Sendable (_ response: Response<Void>, _ newURL: URL) -> Bool
    ) -> RedirectPolicy {
        RedirectPolicy(.custom(decide))
    }
}

// MARK: - Behavior
extension RedirectPolicy {

    enum Behavior: Sendable {

        // MARK: Cases
        case follow
        case dontFollow
        case custom(@Sendable (Response<Void>, URL) -> Bool)
    }
}

// MARK: - Custom string convertible
extension RedirectPolicy: CustomStringConvertible {

    public var description: String {

        switch behavior {
        case .follow:
            "follow"
        case .dontFollow:
            "dontFollow"
        case .custom:
            "custom"
        }
    }
}
