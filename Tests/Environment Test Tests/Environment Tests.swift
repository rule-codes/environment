#if Test
    import Environment
    import Environment_Test
    import Testing

    @Suite struct `Environment Tests` {
        @Test func `a test process runs tests`() {
            #expect(Environment.runsTests)
        }

        @Test func `the arguments and variables decide`() {
            #expect(Environment.testing({ _ in nil }, arguments: ["app", "xctest"]))
            #expect(Environment.testing({ _ in nil }, arguments: ["/bin/swiftpm-testing-helper"]))
            #expect(!Environment.testing({ _ in nil }, arguments: ["app"]))
            #expect(Environment.testing({ $0 == "BAZEL_TEST" ? "1" : nil }, arguments: ["app"]))
        }
    }
#endif
