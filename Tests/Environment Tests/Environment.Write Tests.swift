import Environment
import Kernel
import Testing

enum `Environment.Write Tests` {}

extension `Environment.Write Tests` {
    @Suite
    struct Test {
        @Test
        func `kept leaves a variable that is set as it is`() throws {
            let name = try Environment.Name("__TEST_ENV_WRITE_KEPT_SET__")
            try Environment.write(name.rawValue, to: "first")
            try Environment.write(name.rawValue, to: "second", existing: .kept)
            #expect(Environment.read(name) == "first")
            try Environment.write.unset(name.rawValue)
        }

        @Test
        func `kept sets a variable that is not set`() throws {
            let name = try Environment.Name("__TEST_ENV_WRITE_KEPT_UNSET__")
            do throws(Kernel.Environment.Error) {
                try Environment.write.unset(name.rawValue)
            } catch {}
            try Environment.write(name.rawValue, to: "value", existing: .kept)
            #expect(Environment.read(name) == "value")
            try Environment.write.unset(name.rawValue)
        }

        @Test
        func `kept leaves a variable that is set to the empty text as it is`() throws {
            let name = try Environment.Name("__TEST_ENV_WRITE_KEPT_EMPTY__")
            try Environment.write(name.rawValue, to: "")
            try Environment.write(name.rawValue, to: "value", existing: .kept)
            #expect(Environment.read(name)?.isEmpty == true)
            try Environment.write.unset(name.rawValue)
        }

        @Test
        func `the default replaces a variable that is set`() throws {
            let name = try Environment.Name("__TEST_ENV_WRITE_DEFAULT_REPLACES__")
            try Environment.write(name.rawValue, to: "first")
            try Environment.write(name.rawValue, to: "second")
            #expect(Environment.read(name) == "second")
            try Environment.write.unset(name.rawValue)
        }

        @Test(arguments: ["", "A=B"])
        func `a name the system refuses is an error to write and to unset`(name: String) {
            #expect(throws: Kernel.Environment.Error.self) { try Environment.write(name, to: "value") }
            #expect(throws: Kernel.Environment.Error.self) { try Environment.write.unset(name) }
        }
    }
}
