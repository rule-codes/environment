#if (os(macOS) || os(Linux)) && !DEBUG
    import Test
    import Testing

    extension Allocations {
        @Test
        func `Test.Issue.report() prints an issue no recorder takes`() {
            // CEILING: with no recorder the issue is printed, and the standard library's print allocates twice for any text.
            let issue = Test::Test.Issue(kind: .knownIssueNotRecorded)
            Self.record("Test.Issue.report()", expected: 2) { issue.report() }
        }
    }
#endif
