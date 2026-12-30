#if !hasFeature(Embedded)
    public import Environment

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

        package static var runsTests: Bool {
            let read: (Swift.String) -> Swift.String? = { Environment.read($0) }
            return !previewing(read) && testing(read)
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
            argument == "--testing-library"
                || argument == "swiftpm-testing-helper"
                || argument.hasSuffix("/swiftpm-testing-helper")
                || argument.hasSuffix("-test-runner")
                || argument == "xctest"
                || argument.hasSuffix("/xctest")
                || argument.hasSuffix(".xctest")
        }
    }
#endif
