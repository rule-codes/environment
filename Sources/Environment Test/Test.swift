#if Test && !hasFeature(Embedded)
    internal import Environment
    public import Test

    extension Test {

        public static let isTesting: Bool = {
            _ = Test.Issue.resolve
            if Test.Issue.record != nil { return true }
            return Environment.runsTests
        }()
    }
#endif
