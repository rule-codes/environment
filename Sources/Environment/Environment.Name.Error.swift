extension Environment.Name {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case invalid(Swift.String)
    }
}
