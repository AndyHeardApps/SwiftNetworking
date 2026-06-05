import Foundation
import Security

/// A ``SecretStore`` backed by the system keychain.
///
/// Use `Keychain` to persist OAuth tokens or other credentials across app launches.
/// Pass it to ``OAuthAuthenticationProvider`` as the backing store:
///
/// ```swift
/// let store = Keychain(service: "com.example.myapp")
/// let auth = OAuthAuthenticationProvider(
///     store: store,
///     key: "oauth-token",
///     client: client,
///     tokenURL: #url("https://auth.example.com/token"),
///     clientID: "my-client-id",
///     clientSecret: "my-client-secret"
/// )
/// ```
///
/// Items are stored as generic passwords under the given `service` identifier.
/// The `accessibility` level controls when the keychain item can be read.
///
/// - SeeAlso: ``SecretStore``, ``OAuthAuthenticationProvider``
public struct Keychain: SecretStore {

    // MARK: - Properties

    /// The keychain service identifier used to scope items for this store.
    public let service: String

    /// The accessibility level that controls when items can be read from the keychain.
    public let accessibility: Accessibility

    // MARK: - Initializer

    /// Creates a keychain store scoped to `service`.
    ///
    /// - Parameters:
    ///   - service: A reverse-DNS string identifying your app's keychain items.
    ///   - accessibility: When the keychain item can be read. Defaults to `.afterFirstUnlock`.
    public init(
        service: String,
        accessibility: Accessibility = .afterFirstUnlock
    ) {
        self.service = service
        self.accessibility = accessibility
    }

    // MARK: - SecretStore
    public func data(forKey key: String) throws(SwiftNetworkingError) -> Data? {

        var query = baseQuery(for: key)
        query[kSecReturnData] = true
        query[kSecMatchLimit] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(
            query as CFDictionary,
            &result
        )

        switch status {
        case errSecSuccess:
            return result as? Data
        case errSecItemNotFound:
            return nil
        default:
            throw Self.error(for: status)
        }
    }

    public func setData(
        _ data: Data,
        forKey key: String
    ) throws(SwiftNetworkingError) {

        let updateStatus = SecItemUpdate(
            baseQuery(for: key) as CFDictionary,
            [kSecValueData: data] as CFDictionary
        )

        switch updateStatus {
        case errSecSuccess:
            return
        case errSecItemNotFound:
            var attributes = baseQuery(for: key)
            attributes[kSecValueData] = data
            attributes[kSecAttrAccessible] = accessibility.rawValue
            let addStatus = SecItemAdd(
                attributes as CFDictionary,
                nil
            )

            guard addStatus == errSecSuccess else {
                throw Self.error(for: addStatus)
            }
        default:
            throw Self.error(for: updateStatus)
        }
    }

    public func removeData(forKey key: String) throws(SwiftNetworkingError) {

        let status = SecItemDelete(baseQuery(for: key) as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw Self.error(for: status)
        }
    }
}

// MARK: - Query building
extension Keychain {

    private func baseQuery(for key: String) -> [CFString: Any] {

        [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: key
        ]
    }

    private static func error(for status: OSStatus) -> SwiftNetworkingError {
        .io(NSError(
            domain: NSOSStatusErrorDomain,
            code: Int(status)
        ))
    }
}

// MARK: - Accessibility
extension Keychain {

    /// Controls when a keychain item can be accessed.
    ///
    /// - SeeAlso: Apple's `kSecAttrAccessible` documentation for full details.
    public enum Accessibility: Sendable {

        // MARK: Cases

        /// The item is accessible only while the device is unlocked.
        case whenUnlocked

        /// The item is accessible after the device has been unlocked once since boot. Suitable for background access.
        case afterFirstUnlock

        /// Like ``whenUnlocked`` but the item cannot be transferred to another device.
        case whenUnlockedThisDeviceOnly

        /// Like ``afterFirstUnlock`` but the item cannot be transferred to another device.
        case afterFirstUnlockThisDeviceOnly

        // MARK: Derived
        var rawValue: CFString {

            switch self {
            case .whenUnlocked:
                kSecAttrAccessibleWhenUnlocked
            case .afterFirstUnlock:
                kSecAttrAccessibleAfterFirstUnlock
            case .whenUnlockedThisDeviceOnly:
                kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            case .afterFirstUnlockThisDeviceOnly:
                kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            }
        }
    }
}
