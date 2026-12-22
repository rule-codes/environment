#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Environment
    import Environment_Dependency
    import Testing

    extension Allocations {
        static var environment: UInt {
            let values = Environment.Snapshot.current().values
            var strings: UInt = 0
            for (name, value) in values {
                if name.utf8.count > 15 { strings += 1 }
                if value.utf8.count > 15 { strings += 1 }
            }
            var growth: UInt = 1
            var capacity = 1
            while capacity * 3 / 4 < values.count {
                capacity *= 2
                growth += 1
            }
            return strings + growth
        }

        @Test
        func `Environment.Key.liveValue copies the environment`() {
            // CEILING: reading the environment makes a string of each name and value longer than a small string holds, and grows one dictionary.
            Self.record("Environment.Key.liveValue", expected: Self.environment) { Benchmark.consume(Environment.Key.liveValue) }
        }
    }
#endif
