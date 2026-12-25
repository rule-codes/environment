import Environment
import Kernel
import Testing

enum `Environment.Read Tests` {}

extension `Environment.Read Tests` {
    @Suite
    struct Test {
        @Test
        func `a typed name reads the same value as its text`() throws {
            let name = try Environment.Name("__TEST_ENV_READ_TYPED__")
            try Environment.write(name.rawValue, to: "typed")
            #expect(Environment.read(name) == "typed")
            #expect(Environment.read(name) == Environment.read(name.rawValue))
            try Environment.write.unset(name.rawValue)
            #expect(Environment.read(name) == nil)
        }

        @Test
        func `a variable is set from its write until its unset`() throws {
            let name = "__TEST_ENV_READ_IS_SET__"
            try Environment.write(name, to: "value")
            #expect(Environment.read.isSet(name))
            try Environment.write.unset(name)
            #expect(!Environment.read.isSet(name))
        }

        @Test
        func `nonempty gives a value that is set and not empty`() throws {
            let name = try Environment.Name("__TEST_ENV_READ_NONEMPTY_SET__")
            try Environment.write(name.rawValue, to: "value")
            #expect(Environment.read.nonempty(name) == "value")
            try Environment.write.unset(name.rawValue)
        }

        @Test
        func `nonempty counts an empty value as unset`() throws {
            let name = try Environment.Name("__TEST_ENV_READ_NONEMPTY_EMPTY__")
            try Environment.write(name.rawValue, to: "")
            #expect(Environment.read(name)?.isEmpty == true)
            #expect(Environment.read.nonempty(name) == nil)
            try Environment.write.unset(name.rawValue)
        }

        @Test
        func `nonempty gives nil for a variable that is not set`() throws {
            let name = try Environment.Name("__TEST_ENV_READ_NONEMPTY_UNSET__")
            do throws(Kernel.Environment.Error) {
                try Environment.write.unset(name.rawValue)
            } catch {}
            #expect(Environment.read.nonempty(name) == nil)
        }

        @Test
        func `the task reads a typed name through its overlay`() throws {
            let name = try Environment.Name("__TEST_ENV_TASK_TYPED__")
            Environment.overlay([name.rawValue: "overlay"]) {
                #expect(Environment.task.read(name) == "overlay")
                #expect(Environment.task.nonempty(name) == "overlay")
            }
            #expect(Environment.task.read(name) == nil)
        }

        @Test
        func `the task counts an empty overlay value as unset`() throws {
            let name = try Environment.Name("__TEST_ENV_TASK_EMPTY__")
            Environment.overlay([name.rawValue: ""]) {
                #expect(Environment.task.read(name)?.isEmpty == true)
                #expect(Environment.task.nonempty(name) == nil)
            }
        }
    }
}
