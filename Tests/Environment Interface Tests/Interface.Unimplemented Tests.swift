#if Interface
    import Environment
    import Environment_Interface
    import Environment_Test
    import Interface
    import Synchronization
    import Test
    import Testing

    @Test(.timeLimit(.minutes(1))) private func `every unimplemented fallback reports one issue naming the operation`() async {
        // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
        let reported = Mutex<[String]>([])
        let capture: @Sendable (Test::Test.Issue) -> Void = { issue in reported.withLock { $0.append(issue.description) } }
        let finished = await Test::Test.Issue.$capture.withValue(capture) {
            Interface.Unimplemented.value(output: Void.self, failure: Never.self, operation: "save")
            for await _ in Interface.Unimplemented.value(output: AsyncStream<Int>.self, failure: Never.self, operation: "values") {}
            let stream = Interface.Unimplemented.value(
                output: AsyncThrowingStream<Int, any Swift.Error>.self,
                failure: Never.self,
                operation: "events"
            )
            do throws(any Swift.Error) {
                for try await _ in stream {}
                return true
            } catch {
                return false
            }
        }
        #expect(finished)
        #expect(
            reported.withLock { $0 } == [
                "Unconditional failure: Unimplemented interface operation: save",
                "Unconditional failure: Unimplemented interface operation: values",
                "Unconditional failure: Unimplemented interface operation: events",
            ]
        )
    }

    @Test private func `a test process without the adapter knows it is one`() {
        #expect(Test::Test.isTesting)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.timeLimit(.minutes(1))) private func `a preview tests only where an adapter records issues`() async {
            await #expect(processExitsWith: .success) {
                try Environment.write("XCODE_RUNNING_FOR_PREVIEWS", to: "1")
                #expect(!Environment.runsTests)
                #expect(Test::Test.isTesting == (Test::Test.Issue.record != nil))
            }
        }

        @Test(.timeLimit(.minutes(1))) private func `an unimplemented operation is printed where no adapter records it`() async throws {
            let result = await #expect(processExitsWith: .success, observing: [\.standardOutputContent]) {
                Interface.Unimplemented.value(output: Void.self, failure: Never.self, operation: "save")
            }
            let output = try #require(result).standardOutputContent
            #expect(
                Swift.String(decoding: output, as: UTF8.self)
                    .contains("Unconditional failure: Unimplemented interface operation: save")
            )
        }
    #endif
#endif
