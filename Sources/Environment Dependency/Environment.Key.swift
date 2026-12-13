#if Dependency
    public import Dependency
    public import Environment

    extension Environment {
        @frozen public enum Key {}
    }

    extension Environment.Key: Dependency.Key {
        public typealias Value = Environment.Snapshot

        #if os(WASI)
            public static var liveValue: Environment.Snapshot { Environment.Snapshot() }
        #else
            public static var liveValue: Environment.Snapshot { .effective() }
        #endif

        public static var testValue: Environment.Snapshot { Environment.Snapshot() }
    }

    extension Dependency.Values {
        public var environment: Environment.Snapshot {
            get { self[Environment.Key.self] }
            set { self[Environment.Key.self] = newValue }
        }
    }
#endif
