import Foundation

/// A URL path expressed as an ordered list of components.
///
/// `Path` stores path segments without leading or trailing slashes. When combined
/// with a ``BaseURL``, each component is percent-encoded and joined to form the
/// full request URL.
///
/// Construct a path from a string literal, an array literal, or a
/// `@PathBuilder` closure, then attach it to a request with ``Request/path(_:)-9mhj2``:
///
/// ```swift
/// let userPath: Path = ["v1", "users"]
///
/// Endpoint()
///     .baseURL(#url("https://api.example.com"))
///     .path {
///         "users"
///         userId
///         "profile"
///     }
/// ```
///
/// Paths support `+` concatenation with any ``PathRepresentable``:
///
/// ```swift
/// let base: Path = "v1/users"
/// let full = base + userId
/// ```
///
/// - SeeAlso: ``PathRepresentable``, ``Request/path(_:)-9mhj2``
public struct Path: Hashable, Sendable, PathRepresentable {

    // MARK: - Properties
    private var _pathComponents: [String]

    // MARK: - Initializers

    /// Creates a path from an array of components.
    ///
    /// Each string is split on `/` and stripped of leading/trailing whitespace before storage.
    ///
    /// - Parameter pathComponents: The path segments.
    public init(_ pathComponents: [String] = []) {
        self._pathComponents = pathComponents.pathComponents
    }

    /// Creates a path using a ``PathBuilder`` closure.
    ///
    /// - Parameter path: A result builder that produces the path.
    public init(@PathBuilder path: () -> Path) {
        self = path()
    }
}

// MARK: - Expressible by string literal
extension Path: ExpressibleByStringLiteral {

    /// Creates a path from a string literal, splitting on `/`.
    ///
    /// - Parameter value: A path string, e.g. `"v1/users"`.
    public init(stringLiteral value: StringLiteralType) {
        self._pathComponents = value.pathComponents
    }
}

// MARK: - Expressible by array literal
extension Path: ExpressibleByArrayLiteral {

    /// Creates a path from an array literal of string segments.
    ///
    /// - Parameter elements: Individual path components or slash-separated strings.
    public init(arrayLiteral elements: any StringProtocol...) {
        self._pathComponents = elements
            .flatMap { String($0).pathComponents }
    }
}

// MARK: - Path management
extension Path {

    /// Returns a new path with `newPathComponent` appended.
    ///
    /// - Parameter newPathComponent: A path segment or slash-separated string to append.
    /// - Returns: A new `Path` with the component added.
    @discardableResult
    public func appending(pathComponent newPathComponent: String) -> Path {

        var pathComponents = _pathComponents
        pathComponents.append(contentsOf: newPathComponent.pathComponents)

        return Path(pathComponents)
    }

    /// Returns a new path with `newPathComponents` appended.
    ///
    /// - Parameter newPathComponents: An array of segments to append.
    /// - Returns: A new `Path` with the components added.
    @discardableResult
    public func appending(pathComponents newPathComponents: [String]) -> Path {

        var pathComponents = _pathComponents
        pathComponents.append(
            contentsOf: newPathComponents.flatMap(\.pathComponents)
        )

        return Path(pathComponents)
    }

    /// Returns a new path with the last component removed.
    ///
    /// Returns the path unchanged if it is already empty.
    ///
    /// - Returns: A new `Path` without the last component.
    @discardableResult
    public func droppingLast() -> Path {

        guard !_pathComponents.isEmpty else {
            return self
        }

        var pathComponents = _pathComponents
        pathComponents.removeLast()

        return Path(pathComponents)
    }

    /// Appends a component in place.
    ///
    /// - Parameter newPathComponent: A path segment or slash-separated string to append.
    public mutating func append(pathComponent newPathComponent: String) {

        _pathComponents.append(
            contentsOf: newPathComponent.pathComponents
        )
    }

    /// Appends multiple components in place.
    ///
    /// - Parameter newPathComponents: An array of segments to append.
    public mutating func append(pathComponents newPathComponents: [String]) {

        _pathComponents.append(
            contentsOf: newPathComponents.flatMap(\.pathComponents)
        )
    }

    /// Removes and returns the last component.
    ///
    /// - Returns: The removed component, or `nil` if the path was empty.
    public mutating func dropLast() -> String? {

        guard !_pathComponents.isEmpty else {
            return nil
        }

        return _pathComponents.removeLast()
    }

    /// The last path component, or an empty string if the path is empty.
    public var lastPathComponent: String {
        _pathComponents.last ?? ""
    }

    /// The percent-encoded path string, components joined with `/`.
    public var fullPath: String {

        _pathComponents
            .map { $0.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? $0 }
            .joined(separator: "/")
    }

    /// The individual path segments.
    public var pathComponents: [String] {
        _pathComponents
    }
}

// MARK: - Summation
extension Path {

    /// Concatenates two paths.
    ///
    /// - Parameters:
    ///   - lhs: The base path.
    ///   - rhs: A ``PathRepresentable`` to append.
    /// - Returns: A new `Path` combining both operands.
    public static func +(
        lhs: consuming Self,
        rhs: borrowing some PathRepresentable
    ) -> Self {
        Path(lhs._pathComponents + rhs.pathComponents)
    }
}

// MARK: - Custom string convertible
extension Path: CustomStringConvertible {

    /// The percent-encoded path string.
    public var description: String {
        fullPath
    }
}
