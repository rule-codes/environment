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

    private struct Failure: Swift.Error, Equatable {}

    @Test func `the error of a body leaves the overlay`() async {
        let name = "__TEST_ENV_TASK_THROWS__"
        #expect(throws: Failure()) {
            try Environment.overlay([name: "value"]) { () throws(Failure) in throw Failure() }
        }
        await #expect(throws: Failure()) {
            try await Environment.overlay([name: "value"]) { () async throws(Failure) in throw Failure() }
        }
        #expect(Environment.task.overlay() == nil)
    }

    @Test func `a variable outside the overlay is the process's own`() throws {
        let name = "__TEST_ENV_TASK_PROCESS__"
        try Environment.write(name, to: "process")
        Environment.overlay(["__TEST_ENV_TASK_OTHER__": "overlay"]) {
            #expect(Environment.task.read(name) == "process")
            #expect(Environment.task.isSet(name))
            #expect(Environment.task.effective()[name] == "process")
            #expect(Environment.task.effective()["__TEST_ENV_TASK_OTHER__"] == "overlay")
            #expect(Environment.Snapshot.current()["__TEST_ENV_TASK_OTHER__"] == nil)
        }
        Environment.overlay([name: "overlay"]) {
            #expect(Environment.task.all()[name] == "overlay")
            #expect(Environment.Snapshot.effective()[name] == "overlay")
            #expect(Environment.Snapshot.current()[name] == "process")
        }
        try Environment.write.unset(name)
    }

    @Test(arguments: ["1", "true", "yes", "on", "TRUE", "On"])
    func `a word for yes is true`(word: String) {
        #expect(Environment.Snapshot(["A": word]).bool("A") == true)
    }

    @Test(arguments: ["0", "false", "no", "off", "FALSE", "Off"])
    func `a word for no is false`(word: String) {
        #expect(Environment.Snapshot(["A": word]).bool("A") == false)
    }

    @Test func `another word, or none, is neither`() {
        #expect(Environment.Snapshot(["A": "2"]).bool("A") == nil)
        #expect(Environment.Snapshot(["A": ""]).bool("A") == nil)
        #expect(Environment.Snapshot().bool("A") == nil)
    }
}
