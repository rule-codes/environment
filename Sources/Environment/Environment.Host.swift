extension Environment {

    @frozen public enum Host: Sendable, Equatable {
        case live
        case test
        case preview
    }
}

extension Environment.Host {

    public static var current: Self {
        Self { Environment.task.read($0) }
    }

    public init(
        _ read: (Swift.String) -> Swift.String?,
        arguments: [Swift.String] = CommandLine.arguments
    ) {
        if read("XCODE_RUNNING_FOR_PREVIEWS") == "1" {
            self = .preview
            return
        }
        for name in Self.variables where read(name) != nil {
            self = .test
            return
        }
        if let first = arguments.first, first.hasSuffix("PackageTests") {
            self = .test
            return
        }
        self = arguments.contains(where: Self.names(runner:)) ? .test : .live
    }
}

extension Environment.Host {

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
