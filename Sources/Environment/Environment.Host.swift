extension Environment {

    public enum Host: Sendable, Equatable {
        case live
        case test
        case preview
    }
}

extension Environment.Host {

    public static var current: Self {
        Self { Environment.task.isSet($0) }
    }

    public init(_ isSet: (Swift.String) -> Bool) {
        if isSet("XCODE_RUNNING_FOR_PREVIEWS") {
            self = .preview
            return
        }
        for name in ["XCTestBundlePath", "XCTestConfigurationFilePath", "XCTestSessionIdentifier"]
        where isSet(name) {
            self = .test
            return
        }
        let arguments = CommandLine.arguments
        if arguments.contains("--testing-library") {
            self = .test
            return
        }
        let runner = arguments.first.map { $0.hasSuffix("xctest") || $0.hasSuffix("PackageTests") } ?? false
        self = runner ? .test : .live
    }
}
