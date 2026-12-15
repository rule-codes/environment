#if !os(WASI)

    public import Kernel
    internal import Synchronization

    extension Environment {

        @frozen public struct Write: Sendable {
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
            to value: Swift.String
        ) throws(Kernel.Environment.Error) {
            try Environment.lock.withLock { _ throws(Kernel.Environment.Error) in
                #if os(Windows)
                    try Kernel.Environment.set(name, to: value, existing: .replaced)
                #else
                    unsafe try Kernel.Environment.set(name, to: value, existing: .replaced)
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
