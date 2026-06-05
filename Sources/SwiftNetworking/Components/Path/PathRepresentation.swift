import Foundation

/// A type that can be expressed as URL path components.
///
/// Conform to `PathRepresentable` to use your own types directly anywhere a ``Path``
/// is expected — in ``Request/path(_:)-9mhj2``, ``Path``'s `+` operator, and result builder blocks.
///
/// The only requirement is a `pathComponents` array of already-split strings.
/// Leading and trailing slashes and whitespace are stripped automatically when
/// components are built from strings.
///
/// - SeeAlso: ``Path``, ``Request/path(_:)-9mhj2``
public protocol PathRepresentable {

    // MARK: - Properties

    /// The path expressed as individual components, without leading or trailing slashes.
    var pathComponents: [String] { get }
}

// MARK: - Custom string convertible
extension PathRepresentable where Self: CustomStringConvertible {

    /// The percent-encoded path string formed by joining ``pathComponents`` with `/`.
    public var description: String {

        pathComponents
            .map { $0.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? $0 }
            .joined(separator: "/")
    }
}

// MARK: - Array conformance
extension Array: PathRepresentable where Element: StringProtocol {

    /// Flattens each element into its individual path components.
    public var pathComponents: [String] {
        flatMap { $0.asPathComponents() }
    }
}

// MARK: - String conformance
extension String: PathRepresentable {

    /// Splits the string on `/`, stripping empty segments and whitespace.
    public var pathComponents: [String] {
        asPathComponents()
    }
}

// MARK: - Int conformance
extension Int: PathRepresentable {
    
    public var pathComponents: [String] {
        ["\(self)"]
    }
}

// MARK: - String mapping
extension StringProtocol {

    fileprivate func asPathComponents() -> [String] {

        let characterSet = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "/"))
        return self
            .components(separatedBy: "/")
            .map { $0.trimmingCharacters(in: characterSet) }
            .filter { !$0.isEmpty }
    }
}

// MARK: - Sequence mapping
extension Sequence where Element: StringProtocol {

    fileprivate func asPathComponents() -> [String] {
        flatMap { $0.asPathComponents() }
    }
}
