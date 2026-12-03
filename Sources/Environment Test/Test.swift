#if Test
    internal import Environment
    public import Test

    extension Test {

        /// True in a test process: an adapter is linked, or the process is a test runner (an XCTest bundle or host,
        /// or a Swift Testing run), whether or not it links an adapter.
        public static let isTesting: Bool = {
            _ = Test.Issue.resolve
            if unsafe Test.Issue.record != nil { return true }
            for name in ["XCTestBundlePath", "XCTestConfigurationFilePath", "XCTestSessionIdentifier"]
            where Environment.read.isSet(name) {
                return true
            }
            let arguments = CommandLine.arguments
            if arguments.contains("--testing-library") { return true }
            return arguments.first.map { $0.hasSuffix("xctest") || $0.hasSuffix("PackageTests") } ?? false
        }()
    }
#endif
