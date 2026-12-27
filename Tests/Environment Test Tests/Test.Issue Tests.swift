#if Test
    import Environment
    import Environment_Test
    import Environment_Test_Apple
    import Synchronization
    import Test
    import Testing

    enum `Test.Issue Tests` {}

    extension `Test.Issue Tests` {
        @Suite
        struct Test {
            #if TestApple
                @Test
                func `a reported issue reaches the running test through the adapter it finds by itself`() {
                    withKnownIssue {
                        Test::Test.Issue(kind: .unconditional(Test::Test.Text("reported from library code"))).report()
                    } matching: { issue in
                        issue.description.contains("reported from library code")
                    }
                }
            #endif

            @Test(.timeLimit(.minutes(1)))
            func `a captured issue reaches only the task that captures it`() async {
                // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
                let captured = Mutex<[Swift.String]>([])
                let capture: @Sendable (Test::Test.Issue) -> Void = { issue in
                    captured.withLock { $0.append(issue.description) }
                }
                Test::Test.Issue.$capture.withValue(capture) {
                    Test::Test.Issue(kind: .unconditional(Test::Test.Text("captured"))).report()
                }
                #expect(captured.withLock { $0 } == ["Unconditional failure: captured"])
                #expect(Test::Test.Issue.capture == nil)
            }

            #if os(macOS) || os(Linux) || os(Windows)
                @Test(.timeLimit(.minutes(1)))
                func `a recorder that is set first is kept`() async throws {
                    let result = await #expect(processExitsWith: .success, observing: [\.standardOutputContent]) {
                        Test::Test.Issue.record = { print("recorded:", $0.description) }
                        Test::Test.Issue(kind: .unconditional(Test::Test.Text("first"))).report()
                    }
                    let output = try #require(result).standardOutputContent
                    #expect(Swift.String(decoding: output, as: UTF8.self).contains("recorded: Unconditional failure: first"))
                }

                #if TestApple
                    @Test(.timeLimit(.minutes(1)))
                    func `a preview with the adapter still tests`() async {
                        await #expect(processExitsWith: .success) {
                            try Environment.write("XCODE_RUNNING_FOR_PREVIEWS", to: "1")
                            #expect(!Environment.runsTests)
                            #expect(Test::Test.isTesting)
                        }
                    }

                    @Test(.timeLimit(.minutes(1)))
                    func `an issue outside a running test is printed`() async throws {
                        let result = await #expect(processExitsWith: .success, observing: [\.standardOutputContent]) {
                            await Task.detached {
                                Test::Test.Issue(kind: .unconditional(Test::Test.Text("outside a test"))).report()
                            }.value
                        }
                        let output = try #require(result).standardOutputContent
                        #expect(Swift.String(decoding: output, as: UTF8.self).contains("Unconditional failure: outside a test"))
                    }
                #endif
            #endif

            @Test
            func `a test process knows it is one`() {
                #expect(Test::Test.isTesting)
            }
        }
    }
#endif
