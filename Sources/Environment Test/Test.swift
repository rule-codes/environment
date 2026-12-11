#if Test
    internal import Environment
    public import Test

    extension Test {

        public static let isTesting: Bool = {
            _ = Test.Issue.resolve
            if unsafe Test.Issue.record != nil { return true }
            let read: (Swift.String) -> Swift.String? = { Environment.read($0) }
            return !Environment.previewing(read) && Environment.testing(read)
        }()
    }
#endif
