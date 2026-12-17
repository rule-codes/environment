extension Environment {

    @frozen public struct Name: Sendable, Equatable, Hashable, Comparable, RawRepresentable {
        public let rawValue: Swift.String

        public init(_ text: some StringProtocol) throws(Error) {
            let text = Swift.String(text)
            guard !text.isEmpty, !text.utf8.contains(where: { $0 == 61 || $0 == 0 }) else {
                throw .invalid(text)
            }
            self.rawValue = text
        }

        public init?(rawValue: Swift.String) {
            do throws(Error) {
                try self.init(rawValue)
            } catch {
                return nil
            }
        }
    }
}

extension Environment.Name {
    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
}

extension Environment.Name: CustomStringConvertible {
    public var description: Swift.String { rawValue }
}
