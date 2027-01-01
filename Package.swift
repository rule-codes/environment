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
        .library(name: "Environment", targets: ["Environment"]),
        .library(name: "Environment Test", targets: ["Environment Test"]),
        .library(name: "Environment Test Apple", targets: ["Environment Test Apple"]),
        .library(name: "Environment Interface", targets: ["Environment Interface"]),
        .library(name: "Environment Dependency", targets: ["Environment Dependency"]),
    ],
    traits: [
        .trait(
            name: "Test",
            description:
                "Environment Test: issues from library code reach the running test, or standard output"
        ),
        .trait(
            name: "TestApple",
            description: "Records reported issues into Apple's Swift Testing",
            enabledTraits: ["Test"]
        ),
        .trait(
            name: "Interface",
            description: "Environment Interface: an interface operation a test does not expect reports an issue",
            enabledTraits: ["Test"]
        ),
        .trait(
            name: "Dependency",
            description: "Environment Dependency: the key `environment` of the dependency values"
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/kernel",
            branch: "main",
            traits: [.defaults, .trait(name: "Loader", condition: .when(traits: ["Test"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/test",
            branch: "main",
            traits: [.defaults, .trait(name: "Text", condition: .when(traits: ["TestApple"]))]
        ),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/dependency", branch: "main"),
        .package(url: "https://github.com/rule-codes/source", branch: "main"),
        .package(url: "https://github.com/rule-codes/string", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9899", branch: "main", traits: ["String"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Environment Test",
            dependencies: [
                .target(name: "Environment"),
                .product(name: "Test", package: "test"),
                .product(name: "Source", package: "source"),
                .product(name: "Kernel Loader", package: "kernel"),
            ]
        ),
        .target(name: "Environment Test Apple Shims"),
        .target(
            name: "Environment Test Apple",
            dependencies: [
                .target(name: "Environment Test"),
                .target(name: "Environment Test Apple Shims", condition: .when(platforms: [.linux, .windows], traits: ["TestApple"])),
                .product(name: "Test", package: "test", condition: .when(traits: ["TestApple"])),
                .product(name: "Test Apple", package: "test", condition: .when(traits: ["TestApple"])),
            ]
        ),
        .target(
            name: "Environment Interface",
            dependencies: [
                .target(name: "Environment Test"),
                .product(name: "Interface", package: "interface", condition: .when(traits: ["Interface"])),
                .product(name: "Test", package: "test", condition: .when(traits: ["Interface"])),
            ]
        ),
        .target(
            name: "Environment Dependency",
            dependencies: [
                .target(name: "Environment"),
                .target(name: "Environment Test", condition: .when(traits: ["Dependency"])),
                .product(name: "Dependency", package: "dependency", condition: .when(traits: ["Dependency"])),
            ]
        ),
        .testTarget(
            name: "Environment Dependency Tests",
            dependencies: [
                .target(name: "Environment Dependency"),
                .target(name: "Environment"),
                .product(name: "Dependency Test Support", package: "dependency", condition: .when(traits: ["Dependency"])),
            ]
        ),
        .testTarget(
            name: "Environment Interface Tests",
            dependencies: [
                .target(name: "Environment"),
                .target(name: "Environment Interface"),
                .target(name: "Environment Test"),
                .product(name: "Interface", package: "interface", condition: .when(traits: ["Interface"])),
                .product(name: "Test", package: "test", condition: .when(traits: ["Interface"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Interface"])),
            ]
        ),
        .testTarget(
            name: "Environment Test Tests",
            dependencies: [
                .target(name: "Environment"),
                .target(name: "Environment Test"),
                .target(name: "Environment Test Apple"),
                .product(name: "Test", package: "test"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .target(
            name: "Environment",
            dependencies: [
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
                .product(name: "String", package: "string", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux, .windows])),
                .product(name: "ISO 9899", package: "iso-9899", condition: .when(platforms: [.wasi])),
            ]
        ),
        .testTarget(
            name: "Environment Tests",
            dependencies: [
                .target(name: "Environment"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
