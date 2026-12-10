#if Dependency
    import Environment_Dependency
    import Dependency_Test_Support
    import Environment
    import Testing

    @Suite
    struct `Dependency.Values.EnvironmentKey Tests` {
        @Test
        func `the live environment is the process's effective environment`() {
            @Dependency({ $0.environment }) var environment
            #expect(environment == Environment.Snapshot.effective())
        }

        @Test
        func `detect gives test mode in a test run and preview mode under the preview variable`() {
            #expect(Dependency<Never>.Context.detect() == .test)
            Environment.overlay(["XCODE_RUNNING_FOR_PREVIEWS": "1"]) {
                #expect(Dependency<Never>.Context.detect() == .preview)
            }
        }

        @Test(.dependencies { _ in })
        func `a test starts from an empty environment`() {
            @Dependency({ $0.environment }) var environment
            #expect(environment == Environment.Snapshot())
        }

        @Test(.dependencies { $0.environment = Environment.Snapshot(["PORT": "8080"]) })
        func `a test sets the variables it needs`() {
            @Dependency({ $0.environment }) var environment
            #expect(environment["PORT"].flatMap(Int.init) == 8080)
        }
    }
#endif
