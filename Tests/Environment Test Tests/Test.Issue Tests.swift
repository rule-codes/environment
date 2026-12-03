#if Test
    import Environment_Test
    import Environment_Test_Apple
    import Test
    import Testing

    enum `Test.Issue Tests` {}

    extension `Test.Issue Tests` {
        @Suite
        struct Test {
            #if TestApple
                @Test
                func `a reported issue reaches the running test through the adapter it finds by itself`() {
                    withKnownIssue {
                        Test::Test.Issue(kind: .unconditional(Test::Test.Text("reported from library code"))).report()
                    } matching: { issue in
                        issue.description.contains("reported from library code")
                    }
                }
            #endif

            @Test
            func `a test process knows it is one`() {
                #expect(Test::Test.isTesting)
            }
        }
    }
#endif
