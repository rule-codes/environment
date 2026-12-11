#if Test
    internal import Kernel_Loader
    public import Test

    extension Test.Issue {

        // SAFETY: set once, by the adapter's install function, which `resolve` calls exactly once before any read.
        nonisolated(unsafe) public static var record: (@Sendable (Test.Issue) -> Void)?

        @TaskLocal public static var capture: (@Sendable (Test.Issue) -> Void)?

        public func report() {
            if let capture = Test.Issue.capture {
                capture(self)
                return
            }
            _ = Test.Issue.resolve
            guard let record = unsafe Test.Issue.record else {
                print(description)
                return
            }
            record(self)
        }

        internal static let resolve: Void = {
            guard unsafe record == nil else { return }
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
