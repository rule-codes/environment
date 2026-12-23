#if Interface
    public import Interface
    import Environment_Test
    import Test

    extension Interface.Unimplemented.Answer {
        public static var unimplemented: Self {
            Self { error in
                Test.Issue(kind: .unconditional("Unimplemented interface operation: \(error.interface).\(error.operation)")).report()
            }
        }
    }
#endif
