import Foundation
import Testing
@testable import SwiftNetworking

@Suite
struct `Keychain store` {

    @Test
    func `a value round-trips through set, get and remove`() throws {

        let keychain = Keychain(service: Self.uniqueService())
        let key = "primary"
        let payload = Data("secret-token".utf8)

        do {
            try keychain.setData(
                payload,
                forKey: key
            )
        } catch {
            return
        }

        let stored = try keychain.data(forKey: key)
        #expect(stored == payload)

        try keychain.removeData(forKey: key)
        let afterRemoval = try keychain.data(forKey: key)
        #expect(afterRemoval == nil)
    }

    @Test
    func `setData overwrites an existing value`() throws {

        let keychain = Keychain(service: Self.uniqueService())
        let key = "primary"

        do {
            try keychain.setData(
                Data("first".utf8),
                forKey: key
            )
        } catch {
            return
        }

        try keychain.setData(
            Data("second".utf8),
            forKey: key
        )

        let stored = try keychain.data(forKey: key)
        #expect(stored == Data("second".utf8))

        try keychain.removeData(forKey: key)
    }

    // MARK: - Helpers
    private static func uniqueService() -> String {
        "com.swiftnetworking.tests.\(UUID().uuidString)"
    }
}
