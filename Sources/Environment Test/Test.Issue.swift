#if Test && !hasFeature(Embedded)
    internal import Kernel_Loader
    internal import Synchronization
    public import Test

    extension Test.Issue {

        // SAFETY: a Mutex, not an actor: `report` is synchronous and runs on any thread; it guards only the read and the write of this one closure, never its call.
        private static let recorder = Mutex<(@Sendable (Test.Issue) -> Void)?>(nil)

        package static var record: (@Sendable (Test.Issue) -> Void)? {
            get { recorder.withLock { $0 } }
            set { recorder.withLock { $0 = newValue } }
        }

        @TaskLocal public static var capture: (@Sendable (Test.Issue) -> Void)?

        public func report() {
            if let capture = Test.Issue.capture {
                capture(self)
                return
            }
            _ = Test.Issue.resolve
            guard let record = Test.Issue.record else {
                print(description)
                return
            }
            record(self)
        }

        internal static let resolve: Void = {
            guard record == nil else { return }
            #if !os(WASI)
                let symbol: UnsafeRawPointer
                do throws(Loader.Error) {
                    unsafe symbol = try Loader.Symbol.lookup(name: "swift_issue_reporting_install", in: .default)
                } catch {
                    return
                }
                unsafe unsafeBitCast(symbol, to: (@convention(c) () -> Void).self)()
            #endif
        }()
    }
#endif
