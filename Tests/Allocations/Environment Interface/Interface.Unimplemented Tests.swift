#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Environment_Interface
    import Environment_Test
    import Interface
    import Test
    import Testing

    extension Allocations {
        private func capturing(_ body: () -> Void) {
            let ignore: @Sendable (Test::Test.Issue) -> Void = { _ in }
            Test::Test.Issue.$capture.withValue(ignore, operation: body)
        }

        @Test
        func `Interface.Unimplemented.value of Void builds the issue's message`() {
            // CEILING: the issue holds a message that names the operation.
            capturing {
                Self.record(
                    "Interface.Unimplemented.value(output: Void.Type, failure: Failure.Type, operation: String)",
                    expected: 3
                ) { Interface.Unimplemented.value(output: Void.self, failure: Never.self, operation: "save") }
            }
        }

        @Test
        func `Interface.Unimplemented.value of AsyncStream builds the message and the stream`() {
            // CEILING: the issue holds its message, and the returned stream holds its own storage.
            capturing {
                Self.record(
                    "Interface.Unimplemented.value(output: AsyncStream<Element>.Type, failure: Never.Type, operation: String)",
                    expected: 5
                ) { Benchmark.consume(Interface.Unimplemented.value(output: AsyncStream<Int>.self, failure: Never.self, operation: "values")) }
            }
        }

        @Test
        func `Interface.Unimplemented.value of AsyncThrowingStream builds the message and the stream`() {
            // CEILING: the issue holds its message, and the returned stream holds its own storage.
            capturing {
                Self.record(
                    "Interface.Unimplemented.value(output: AsyncThrowingStream<Element, any Swift.Error>.Type, failure: Never.Type, operation: String)",
                    expected: 6
                ) {
                    Benchmark.consume(
                        Interface.Unimplemented.value(
                            output: AsyncThrowingStream<Int, any Swift.Error>.self,
                            failure: Never.self,
                            operation: "events"
                        )
                    )
                }
            }
        }
    }
#endif
