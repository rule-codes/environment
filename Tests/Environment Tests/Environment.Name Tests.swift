import Testing

@testable import Environment

enum `Environment.Name Tests` {}

extension `Environment.Name Tests` {
    @Suite
    struct Test {
        @Test(arguments: ["PATH", "HOME", "POSTGRES_DB", "a.b", "1"])
        func `a valid name round-trips`(_ value: String) throws {
            #expect(try Environment.Name(value).description == value)
        }

        @Test(arguments: ["", "A=B", "=", "A\u{0}B"])
        func `an empty name or one with an equals sign or a NUL is rejected`(_ value: String) {
            #expect(throws: Environment.Name.Error.self) { try Environment.Name(value) }
        }

        @Test
        func `names order by their text`() throws {
            #expect(try Environment.Name("A") < Environment.Name("B"))
        }
    }
}
