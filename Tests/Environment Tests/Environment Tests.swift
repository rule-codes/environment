import Environment
import Kernel
import Testing

enum `Environment Tests` {}

extension `Environment Tests` {
    @Suite
    struct Test {
        @Test
        func `Read existing PATH variable`() {
            let path = Environment.read("PATH")
            #expect(path != nil)
        }

        @Test
        func `Read non-existent variable`() {
            let value = Environment.read("__NONEXISTENT_VAR_FOR_TESTING__")
            #expect(value == nil)
        }

        @Test
        func `Write and read variable`() throws {
            let testName = "__TEST_ENV_VAR__"
            let testValue = "test_value_123"

            do throws(Kernel.Environment.Error) {
                try Environment.write.unset(testName)
            } catch {}

            try Environment.write(testName, to: testValue)

            let readValue = Environment.read(testName)
            #expect(readValue == testValue)

            try Environment.write.unset(testName)
            #expect(Environment.read(testName) == nil)
        }

        @Test
        func `Read all environment variables`() {
            let all = Environment.read.all()

            #expect(all.contains { $0.key.uppercased() == "PATH" })
            #expect(all.count > 0)
        }

        @Test
        func `Snapshot typed accessors`() {
            let snapshot = Environment.Snapshot([
                "TEXT": "value",
                "TRUE": "YeS",
                "FALSE": "off",
                "URL": "https://example.com",
            ])

            #expect(snapshot.string("TEXT") == "value")
            #expect(snapshot.bool("TRUE") == true)
            #expect(snapshot.bool("FALSE") == false)
            #expect(snapshot.url("URL") == "https://example.com")
            #expect(snapshot.bool("TEXT") == nil)
        }

        @Test
        func `TaskLocal overlay`() async throws {
            let testName = "__TEST_OVERLAY_VAR__"

            do throws(Kernel.Environment.Error) {
                try Environment.write.unset(testName)
            } catch {}
            #expect(Environment.read(testName) == nil)

            Environment.overlay([testName: "overlay_value"]) {

                #expect(Environment.task.read(testName) == "overlay_value")

                #expect(Environment.read(testName) == nil)
            }

            #expect(Environment.task.read(testName) == nil)
        }
    }
}

extension `Environment Tests` {
    @Suite
    struct Host {
        @Test
        func `a test run is hosted by a test runner`() {
            #expect(Environment.Host.current == .test)
        }

        @Test
        func `the preview variable wins over the test runner`() {
            Environment.overlay(["XCODE_RUNNING_FOR_PREVIEWS": "1"]) {
                #expect(Environment.Host.current == .preview)
            }
        }

        @Test
        func `the preview variable counts only when it is 1`() {
            #expect(Environment.Host({ _ in nil }, arguments: ["app"]) == .live)
            #expect(Environment.Host({ $0 == "XCODE_RUNNING_FOR_PREVIEWS" ? "0" : nil }, arguments: ["app"]) == .live)
            #expect(Environment.Host({ $0 == "XCODE_RUNNING_FOR_PREVIEWS" ? "1" : nil }, arguments: ["app"]) == .preview)
        }

        @Test(arguments: ["XCTestBundlePath", "XCTestBundleInjectPath", "XCTestConfigurationFilePath", "XCTestSessionIdentifier", "BAZEL_TEST"])
        func `a test variable names a test`(name: Swift.String) {
            #expect(Environment.Host({ $0 == name ? "" : nil }, arguments: ["app"]) == .test)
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
            #expect(Environment.Host({ _ in nil }, arguments: arguments) == .test)
        }

        @Test
        func `an argument that only ends as a runner does not name a test`() {
            #expect(Environment.Host({ _ in nil }, arguments: ["/bin/app", "notxctest", "PackageTests"]) == .live)
        }
    }
}
