#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Environment
    import Testing

    extension Allocations {
        /// Reading the environment makes a string of each name and value longer than a small string holds, and grows a
        /// dictionary to hold them all: the count follows the environment of the process.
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
        func `Environment.Snapshot.current() copies the environment`() {
            Self.record("Environment.Snapshot.current()", expected: Self.environment) { Benchmark.consume(Environment.Snapshot.current()) }
        }

        @Test
        func `Environment.Snapshot.effective() copies the environment`() {
            Self.record("Environment.Snapshot.effective()", expected: Self.environment) { Benchmark.consume(Environment.Snapshot.effective()) }
        }

        @Test
        func `Environment.Dotenv.init(parsing:) builds its bytes, its entries and a dictionary`() {
            Self.record("Environment.Dotenv.init(parsing:)", expected: 11) {
                Benchmark.consume(try? Environment.Dotenv(parsing: "NAME=value\nQUOTED=\"a quoted value of some length\"\n"))
            }
        }
    }
#endif
