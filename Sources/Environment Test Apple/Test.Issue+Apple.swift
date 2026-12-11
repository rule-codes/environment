#if TestApple
    internal import Environment_Test
    internal import Test
    internal import Test_Apple
    internal import Testing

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
