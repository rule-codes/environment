#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Environment
    import Testing

    extension Allocations {
        @Test
        func `Environment.Write sets a variable with one entry`() {
            // CEILING: the process environment holds the entry that joins the name and the value.
            Self.record("Environment.Write.callAsFunction(_:to:existing:)", expected: 1) {
                do {
                    Benchmark.consume(try Environment.write("ALLOCATION_COUNTED_NAME", to: "a value longer than a small string"))
                } catch {
                }
            }
        }
    }
#endif
