import Environment
import Testing

@Suite struct `Environment.Task Tests` {
    @Test func `a name is made from its raw value only when it is one`() {
        #expect(Environment.Name(rawValue: "PATH")?.rawValue == "PATH")
        #expect(Environment.Name(rawValue: "A=B") == nil)
    }

    @Test func `a snapshot takes and drops a value by its name`() {
        var snapshot = Environment.Snapshot()
        snapshot["A"] = "1"
        #expect(snapshot == Environment.Snapshot(["A": "1"]))
        snapshot["A"] = nil
        #expect(snapshot == Environment.Snapshot())
    }

    @Test func `an overlay sets a variable for the task and no longer after it`() {
        let name = "__TEST_ENV_TASK_IS_SET__"
        #expect(!Environment.read.isSet(name))
        #expect(!Environment.task.isSet(name))
        Environment.overlay([name: "value"]) {
            #expect(Environment.task.isSet(name))
            #expect(!Environment.read.isSet(name))
            #expect(Environment.task.all()[name] == "value")
            #expect(Environment.task.overlay() == Environment.Snapshot([name: "value"]))
        }
        #expect(Environment.task.overlay() == nil)
        #expect(Environment.task.all()[name] == nil)
    }

    @Test func `an overlay holds in an async body`() async {
        let name = "__TEST_ENV_TASK_ASYNC__"
        let read = await Environment.overlay([name: "value"]) { () async -> String? in
            return Environment.task.read(name)
        }
        #expect(read == "value")
        #expect(Environment.task.read(name) == nil)
    }
}
