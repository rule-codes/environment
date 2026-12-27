#if !os(WASI)

    public import Kernel
    internal import Synchronization

    #if !os(Windows)
        internal import ISO_9899_String
        internal import String
    #endif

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
                    try name.withISO9899View { name throws(Kernel.Environment.Error) in
                        try value.withISO9899View { value throws(Kernel.Environment.Error) in
                            try unsafe Kernel.Environment.set(name.pointer, to: value.pointer, existing: existing)
                        }
                    }
                #endif
            }
        }

        public func unset(_ name: Swift.String) throws(Kernel.Environment.Error) {
            try Environment.lock.withLock { _ throws(Kernel.Environment.Error) in
                #if os(Windows)
                    try Kernel.Environment.unset(name)
                #else
                    try name.withISO9899View { name throws(Kernel.Environment.Error) in
                        try unsafe Kernel.Environment.unset(name.pointer)
                    }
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
