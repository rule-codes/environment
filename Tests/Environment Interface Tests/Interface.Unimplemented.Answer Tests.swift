#if Interface
    import Environment_Interface
    import Environment_Test
    import Interface
    import Synchronization
    import Test
    import Standard_Library_Extensions_Test_Support
    import Testing

    enum Ledger {
        enum Failure: Swift.Error, Interface.Unimplemented.Carrier {
            case closed
            case unimplemented(Interface.Unimplemented.Error)
        }

        @Interface
        struct Log: Log.Interface, Sendable {
            protocol Interface {
                func append(_ line: String)
                func lines() -> AsyncStream<String>
            }
        }

        @Interface
        struct Book: Book.Interface, Sendable {
            protocol Interface {
                var log: Ledger.Log { get }
                func balance(of account: String) async throws(Ledger.Failure) -> Int
                func owner(of account: String) -> String?
                func events() -> AsyncThrowingStream<Int, any Swift.Error>
                func close() async throws(Ledger.Failure)
            }
        }
    }

    @Test(.hang) private func `an unimplemented interface reports each operation, its children included`() async {
        // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
        let reported = Mutex<[String]>([])
        let capture: @Sendable (Test::Test.Issue) -> Void = { issue in reported.withLock { $0.append(issue.description) } }
        let book = Ledger.Book(answering: .unimplemented)
        let outcome = await Test::Test.Issue.$capture.withValue(capture) {
            book.log.append("opened")
            for await _ in book.log.lines() {}
            let owner = book.owner(of: "a")
            let stream = book.events()
            var finished = false
            do throws(any Swift.Error) {
                for try await _ in stream {}
                finished = true
            } catch {}
            var unimplemented: Interface.Unimplemented.Error?
            do throws(Ledger.Failure) {
                _ = try await book.balance(of: "a")
            } catch {
                if case .unimplemented(let carried) = error { unimplemented = carried }
            }
            return (owner, finished, unimplemented)
        }
        #expect(outcome.0 == nil)
        #expect(outcome.1)
        #expect(outcome.2?.interface == "Book")
        #expect(outcome.2?.operation == "balance")
        #expect(
            reported.withLock { $0 } == [
                "Unconditional failure: Unimplemented interface operation: Log.append",
                "Unconditional failure: Unimplemented interface operation: Log.lines",
                "Unconditional failure: Unimplemented interface operation: Book.owner",
                "Unconditional failure: Unimplemented interface operation: Book.events",
                "Unconditional failure: Unimplemented interface operation: Book.balance",
            ]
        )
    }
#endif
