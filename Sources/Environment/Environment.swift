internal import Synchronization

@frozen public enum Environment {}

extension Environment {

    // swift-linter:disable:next lock without reason
    // REASON: the lock serialises getenv and setenv; the state is the process's environment, outside Swift, so no value can own it, and every caller is synchronous.
    internal static let lock = Mutex<Void>(())
}

extension Environment {

    public static func previewing(_ read: (Swift.String) -> Swift.String?) -> Bool {
        read("XCODE_RUNNING_FOR_PREVIEWS") == "1"
    }

    public static func testing(
        _ read: (Swift.String) -> Swift.String?,
        arguments: [Swift.String] = CommandLine.arguments
    ) -> Bool {
        for name in variables where read(name) != nil {
            return true
        }
        if let first = arguments.first, first.hasSuffix("PackageTests") {
            return true
        }
        return arguments.contains(where: names(runner:))
    }
}

extension Environment {

    private static var variables: [Swift.String] {
        [
            "XCTestBundlePath",
            "XCTestBundleInjectPath",
            "XCTestConfigurationFilePath",
            "XCTestSessionIdentifier",
            "BAZEL_TEST",
        ]
    }

    private static func names(runner argument: Swift.String) -> Bool {
        if argument == "--testing-library" { return true }
        let name = argument.lastIndex(of: "/").map { argument[argument.index(after: $0)...] } ?? argument[...]
        return name == "swiftpm-testing-helper"
            || name.hasSuffix("-test-runner")
            || name == "xctest"
            || name.hasSuffix(".xctest")
    }
}
