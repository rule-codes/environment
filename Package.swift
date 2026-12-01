// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "environment",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [

        .library(name: "Environment Core", targets: ["Environment Core"]),

        .library(name: "Environment", targets: ["Environment"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/strings", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9899", branch: "main"),
    ],
    targets: [
        .target(
            name: "Environment Core",
            dependencies: [],
            path: "Sources/Environment Core"
        ),
        .target(
            name: "Environment",
            dependencies: [
                .target(name: "Environment Core"),
                .product(
                    name: "Kernel",
                    package: "kernel",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux, .windows])
                ),
                .product(
                    name: "Strings",
                    package: "strings",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux, .windows])
                ),
                .product(name: "ISO 9899", package: "iso-9899", condition: .when(platforms: [.wasi])),
            ],
            path: "Sources/Environment"
        ),
        .testTarget(
            name: "Environment Core Tests",
            dependencies: [
                .target(name: "Environment Core")
            ]
        ),
        .testTarget(
            name: "Environment Tests",
            dependencies: [
                .target(name: "Environment")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
