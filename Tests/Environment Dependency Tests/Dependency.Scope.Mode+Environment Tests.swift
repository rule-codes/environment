#if Dependency
    import Environment_Dependency
    import Environment
    import Testing

    @Suite
    struct `Dependency.Scope.Mode+Environment Tests` {
        @Test
        func `a test run is hosted by a test runner`() {
            #expect(Dependency<Never>.Context.detect() == .test)
        }

        @Test
        func `the preview variable wins over the test runner`() {
            Environment.overlay(["XCODE_RUNNING_FOR_PREVIEWS": "1"]) {
                #expect(Dependency<Never>.Context.detect() == .preview)
            }
        }

        @Test
        func `the preview variable counts only when it is 1`() {
            #expect(__Dependency.Scope.Mode({ _ in nil }, arguments: ["app"]) == .live)
            #expect(__Dependency.Scope.Mode({ $0 == "XCODE_RUNNING_FOR_PREVIEWS" ? "0" : nil }, arguments: ["app"]) == .live)
            #expect(__Dependency.Scope.Mode({ $0 == "XCODE_RUNNING_FOR_PREVIEWS" ? "1" : nil }, arguments: ["app"]) == .preview)
        }

        @Test(arguments: ["XCTestBundlePath", "XCTestBundleInjectPath", "XCTestConfigurationFilePath", "XCTestSessionIdentifier", "BAZEL_TEST"])
        func `a test variable names a test`(name: Swift.String) {
            #expect(__Dependency.Scope.Mode({ $0 == name ? "" : nil }, arguments: ["app"]) == .test)
        }

        @Test(arguments: [
            ["/usr/libexec/swiftpm-testing-helper"],
            ["/out/app-test-runner"],
            ["app", "--testing-library", "swift-testing"],
            ["/usr/bin/xctest", "Bundle"],
            ["app", "/build/AppTests.xctest"],
            ["/build/AppPackageTests"],
        ])
        func `a test runner among the arguments names a test`(arguments: [Swift.String]) {
            #expect(__Dependency.Scope.Mode({ _ in nil }, arguments: arguments) == .test)
        }

        @Test
        func `an argument that only ends as a runner does not name a test`() {
            #expect(__Dependency.Scope.Mode({ _ in nil }, arguments: ["/bin/app", "notxctest", "PackageTests"]) == .live)
        }
    }
#endif
