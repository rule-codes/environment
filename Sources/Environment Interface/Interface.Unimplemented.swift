#if Interface
    public import Interface
    #if !hasFeature(Embedded)
        import Environment_Test
        import Test
    #endif

    extension Interface.Unimplemented {
        public static func value<Failure: Swift.Error>(output: Void.Type, failure: Failure.Type, operation: String) throws(Failure) {
            report(operation)
        }

        public static func value<Element>(
            output: AsyncThrowingStream<Element, any Swift.Error>.Type,
            failure: Never.Type,
            operation: String
        ) -> AsyncThrowingStream<Element, any Swift.Error> {
            report(operation)
            return AsyncThrowingStream { $0.finish() }
        }

        public static func value<Element>(
            output: AsyncStream<Element>.Type,
            failure: Never.Type,
            operation: String
        ) -> AsyncStream<Element> {
            report(operation)
            return AsyncStream { $0.finish() }
        }

        static func report(_ operation: String) {
            #if hasFeature(Embedded)
                print("Unimplemented interface operation: \(operation)")
            #else
                Test.Issue(kind: .unconditional("Unimplemented interface operation: \(operation)")).report()
            #endif
        }
    }
#endif
