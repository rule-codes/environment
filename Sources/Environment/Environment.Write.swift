#if !os(WASI)

    public import Kernel
    internal import Synchronization

    extension Environment {

        @frozen public struct Write {
            @usableFromInline
            internal init() {}
        }
    }

    extension Environment {

        public static var write: Write { Write() }
    }

    extension Environment.Write {

        public func callAsFunction(
            _ name: Swift.String,
            to value: Swift.String,
            existing: Kernel.Environment.Existing = .replaced
        ) throws(Kernel.Environment.Error) {
            try Environment.lock.withLock { _ throws(Kernel.Environment.Error) in
                #if os(Windows)
                    try Kernel.Environment.set(name, to: value, existing: existing)
                #else
                    unsafe try Kernel.Environment.set(name, to: value, existing: existing)
                #endif
            }
        }

        public func unset(_ name: Swift.String) throws(Kernel.Environment.Error) {
            try Environment.lock.withLock { _ throws(Kernel.Environment.Error) in
                #if os(Windows)
                    try Kernel.Environment.unset(name)
                #else
                    unsafe try Kernel.Environment.unset(name)
                #endif
            }
        }
    }

#endif

#if (!os(WASI))
    extension Environment.Write: Swift.Equatable {}
#endif
#if (!os(WASI))
    extension Environment.Write: Swift.Hashable {}
#endif
