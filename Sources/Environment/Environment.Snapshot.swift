extension Environment {

    @frozen public struct Snapshot: Sendable, Hashable {

        public var values: [Swift.String: Swift.String]
    }
}

extension Environment.Snapshot {

    public init() {
        self.values = [:]
    }

    public init(_ values: [Swift.String: Swift.String]) {
        self.values = values
    }
}

extension Environment.Snapshot {

    public subscript(name: Swift.String) -> Swift.String? {
        get { values[name] }
        set { values[name] = newValue }
    }
}

extension Environment.Snapshot {

    public init(_ dotenv: Environment.Dotenv) {
        self.init(dotenv.values)
    }
}

extension Environment.Snapshot {

    public func string(_ key: Swift.String) -> Swift.String? {
        self[key]
    }

    public func bool(_ key: Swift.String) -> Swift.Bool? {
        guard let value = self[key]?.lowercased() else { return nil }
        switch value {
        case "1", "true", "yes", "on": return true
        case "0", "false", "no", "off": return false
        default: return nil
        }
    }

    public func url(_ key: Swift.String) -> Swift.String? {
        self[key]
    }
}

#if !os(WASI)

    extension Environment.Snapshot {

        public static func current() -> Self {
            Self(Environment.read.all())
        }

        public static func effective() -> Self {
            Environment.task.effective()
        }
    }

#endif
