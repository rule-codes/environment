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
    }
}
