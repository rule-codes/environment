#if Interface
    public import Interface

    extension Interface.Unimplemented.Answer {
        public static var unimplemented: Self {
            Self { error in
                Interface.Unimplemented.report("\(error.interface).\(error.operation)")
            }
        }
    }
#endif
