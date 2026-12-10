#if Test
    internal import Environment
    public import Test

    extension Test {

        public static let isTesting: Bool = {
            _ = Test.Issue.resolve
            if unsafe Test.Issue.record != nil { return true }
            return Environment.Host { Environment.read($0) } == .test
        }()
    }
#endif
