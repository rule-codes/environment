extension Environment.Name {
    @frozen public enum Error: Swift.Error, Equatable {
        case invalid(Swift.String)
    }
}

extension Environment.Name.Error: Swift.Hashable {}
