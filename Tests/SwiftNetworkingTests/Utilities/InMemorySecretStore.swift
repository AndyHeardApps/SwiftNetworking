import Foundation
import Synchronization
@testable import SwiftNetworking

final class InMemorySecretStore: SecretStore {

    // MARK: - Storage
    private let storage: Mutex<[String: Data]>

    // MARK: - Initializer
    init(_ initial: [String: Data] = [:]) {
        storage = Mutex(initial)
    }

    // MARK: - SecretStore
    func data(forKey key: String) throws(SwiftNetworkingError) -> Data? {
        storage.withLock { $0[key] }
    }

    func setData(
        _ data: Data,
        forKey key: String
    ) throws(SwiftNetworkingError) {
        storage.withLock { $0[key] = data }
    }

    func removeData(forKey key: String) throws(SwiftNetworkingError) {
        storage.withLock { let _ = $0.removeValue(forKey: key) }
    }
}
