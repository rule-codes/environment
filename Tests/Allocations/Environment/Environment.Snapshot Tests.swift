#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Environment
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
        func `Environment.Snapshot.current() copies the environment`() {
            // CEILING: reading the environment makes a string of each name and value longer than a small string holds, and grows one dictionary.
            Self.record("Environment.Snapshot.current()", expected: Self.environment) { Benchmark.consume(Environment.Snapshot.current()) }
        }

        @Test
        func `Environment.Snapshot.effective() copies the environment`() {
            // CEILING: reading the environment makes a string of each name and value longer than a small string holds, and grows one dictionary.
            Self.record("Environment.Snapshot.effective()", expected: Self.environment) { Benchmark.consume(Environment.Snapshot.effective()) }
        }

        @Test
        func `Environment.Read.all() copies the environment`() {
            // CEILING: reading the environment makes a string of each name and value longer than a small string holds, and grows one dictionary.
            Self.record("Environment.Read.all()", expected: Self.environment) { Benchmark.consume(Environment.read.all()) }
        }

        @Test
        func `Environment.Task.all() copies the environment`() {
            // CEILING: reading the environment makes a string of each name and value longer than a small string holds, and grows one dictionary.
            Self.record("Environment.Task.all()", expected: Self.environment) { Benchmark.consume(Environment.task.all()) }
        }

        @Test
        func `Environment.Task.effective() copies the environment`() {
            // CEILING: reading the environment makes a string of each name and value longer than a small string holds, and grows one dictionary.
            Self.record("Environment.Task.effective()", expected: Self.environment) { Benchmark.consume(Environment.task.effective()) }
        }

        @Test
        func `Environment.Dotenv.init(parsing:) builds its bytes, its entries and a dictionary`() {
            // CEILING: the parser copies the text into bytes, builds each entry's name and value, and a dictionary of them.
            Self.record("Environment.Dotenv.init(parsing:)", expected: 11) {
                do {
                    Benchmark.consume(try Environment.Dotenv(parsing: "NAME=value\nQUOTED=\"a quoted value of some length\"\n"))
                } catch {
                }
            }
        }
    }
#endif
