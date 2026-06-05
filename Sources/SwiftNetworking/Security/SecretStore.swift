import Foundation

/// A key-value store for persisting sensitive data such as tokens and credentials.
///
/// Conform to `SecretStore` to provide a custom storage backend. ``Keychain`` is the
/// built-in implementation backed by the system keychain and is the recommended choice
/// for production apps. Pass a store to ``OAuthAuthenticationProvider`` to persist
/// OAuth tokens across sessions.
///
/// - SeeAlso: ``Keychain``, ``OAuthAuthenticationProvider``
public protocol SecretStore: Sendable {

    // MARK: - Functions

    /// Reads the raw data stored for `key`.
    ///
    /// - Parameter key: The string key to look up.
    /// - Returns: The stored data, or `nil` if no value exists for `key`.
    /// - Throws: ``SwiftNetworkingError`` if the underlying store cannot be read.
    func data(forKey key: String) throws(SwiftNetworkingError) -> Data?

    /// Stores raw data under `key`, replacing any existing value.
    ///
    /// - Parameters:
    ///   - data: The bytes to persist.
    ///   - key: The string key under which to store the data.
    /// - Throws: ``SwiftNetworkingError`` if the underlying store cannot be written.
    func setData(
        _ data: Data,
        forKey key: String
    ) throws(SwiftNetworkingError)

    /// Deletes the value for `key`.
    ///
    /// A no-op if no value exists for `key`.
    ///
    /// - Parameter key: The string key whose value should be deleted.
    /// - Throws: ``SwiftNetworkingError`` if the underlying store cannot be written.
    func removeData(forKey key: String) throws(SwiftNetworkingError)
}
