extension Environment {

    @frozen public struct Dotenv: Hashable {

        public var values: [Swift.String: Swift.String]
    }
}

extension Environment.Dotenv {

    public init(parsing text: Swift.String) throws(Environment.Dotenv.Error) {
        var reader = Reader(text)
        var values: [Swift.String: Swift.String] = [:]
        while let (key, value) = try reader.record() {
            values[key] = value
        }
        self.values = values
    }
}
