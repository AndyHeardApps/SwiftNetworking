import os

// MARK: - Shared logger
extension Logger {

    @usableFromInline
    static let swiftNetworking = Logger(
        subsystem: "SwiftNetworking",
        category: "SwiftNetworking"
    )
}
