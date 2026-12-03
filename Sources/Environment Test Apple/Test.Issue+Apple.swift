#if TestApple
    internal import Environment_Test
    internal import Test
    internal import Test_Apple
    internal import Testing

    /// The adapter that records each reported issue into the Swift Testing test that is running, through
    /// swift-test-apple's recorder, and prints it when no test is running. Environment Test finds it by this C name
    /// and calls it when the process first reports.
    @c(swift_issue_reporting_install)
    func install() {
        unsafe Test::Test.Issue.record = { issue in
            guard Testing.Test.current != nil else {
                print(issue.description)
                return
            }
            Test::Test.Apple.Recorder().record(issue)
        }
    }
#endif
