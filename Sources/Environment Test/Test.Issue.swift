#if Test
    internal import Kernel_Loader
    public import Test

    extension Test.Issue {

        // WHY: set once, by the adapter's install function, which `resolve` calls exactly once before any read.
        /// What an adapter does with an issue. The adapter sets it when the process first reports.
        nonisolated(unsafe) public static var record: (@Sendable (Test.Issue) -> Void)?

        /// Sends this issue to the running test through the adapter, or prints its description when there is none.
        /// Code that is not a test reports here.
        public func report() {
            _ = Test.Issue.resolve
            guard let record = unsafe Test.Issue.record else {
                print(description)
                return
            }
            record(self)
        }

        /// Finds an adapter linked into the process, by the C name it exports, and lets it install itself.
        internal static let resolve: Void = {
            guard unsafe record == nil else { return }
            // WHY: WebAssembly loads no code at run time: no testing library is found by name there.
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
