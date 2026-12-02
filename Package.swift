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
        .library(name: "Issue Reporting", targets: ["Issue Reporting"]),
        .library(name: "Issue Reporting Apple Testing", targets: ["Issue Reporting Apple Testing"]),
    ],
    traits: [
        .trait(
            name: "Test",
            description: "Issue Reporting: issues from library code reach the running test, or standard output"
        ),
        .trait(
            name: "AppleTesting",
            description: "Records reported issues into Apple's Swift Testing",
            enabledTraits: ["Test"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/kernel",
            branch: "main",
            traits: [.defaults, .trait(name: "Loader", condition: .when(traits: ["Test"]))]
        ),
        .package(url: "https://github.com/rule-codes/test", branch: "main"),
        .package(url: "https://github.com/rule-codes/source", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9899", branch: "main"),
    ],
    targets: [
        .target(
            name: "Issue Reporting",
            dependencies: [
                .target(name: "Environment"),
                .product(name: "Test", package: "test"),
                .product(name: "Source", package: "source"),
                .product(name: "Loader", package: "kernel"),
            ]
        ),
        .target(
            name: "Issue Reporting Apple Testing",
            dependencies: [
                .target(name: "Issue Reporting"),
                .product(name: "Test", package: "test"),
                .product(name: "Test Apple", package: "test"),
            ]
        ),
        .testTarget(
            name: "Issue Reporting Tests",
            dependencies: [
                .target(name: "Issue Reporting"),
                .target(name: "Issue Reporting Apple Testing"),
                .product(name: "Test", package: "test"),
                .product(name: "Source", package: "source"),
            ]
        ),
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
                    name: "ISO 9899 String",
                    package: "iso-9899",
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
