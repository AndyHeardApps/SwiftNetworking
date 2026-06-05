// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
import CompilerPluginSupport

let package = Package(
    name: "SwiftNetworking",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .watchOS(.v11),
        .tvOS(.v18),
        .visionOS(.v2)
    ],
    products: [
        .library(
            name: "SwiftNetworking",
            targets: ["SwiftNetworking"]
        ),
        .library(
            name: "SwiftNetworkingTesting",
            targets: ["SwiftNetworkingTesting"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/apple/swift-collections",
            from: "1.5.0"
        ),
        .package(
            url: "https://github.com/swiftlang/swift-syntax",
            from: "603.0.1"
        ),
        .package(
            url: "https://github.com/pointfreeco/swift-macro-testing",
            from: "0.6.5"
        )
    ],
    targets: [
        .target(
            name: "SwiftNetworking",
            dependencies: [
                "SwiftNetworkingMacros",
                .product(name: "OrderedCollections", package: "swift-collections")
            ]
        ),
        .testTarget(
            name: "SwiftNetworkingTests",
            dependencies: ["SwiftNetworking"]
        ),
        .target(
            name: "SwiftNetworkingTesting",
            dependencies: [
                "SwiftNetworking",
                .product(name: "OrderedCollections", package: "swift-collections")
            ]
        ),
        .testTarget(
            name: "SwiftNetworkingTestingTests",
            dependencies: [
                "SwiftNetworkingTesting",
                "SwiftNetworking"
            ]
        ),
        .macro(
            name: "SwiftNetworkingMacros",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "SwiftNetworkingMacrosTests",
            dependencies: [
                .target(name: "SwiftNetworkingMacros"),
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
                .product(name: "MacroTesting", package: "swift-macro-testing")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

// MARK: - Apply swift settings
let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("StrictConcurrency"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
]

for target in package.targets {
    var settings = target.swiftSettings ?? []
    settings.append(contentsOf: swiftSettings)
    target.swiftSettings = settings
}
