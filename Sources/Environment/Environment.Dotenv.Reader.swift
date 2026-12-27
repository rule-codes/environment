extension Environment.Dotenv {

    internal struct Reader {

        private var rest: Swift.ArraySlice<Swift.UInt8>

        private var line = 1

        internal init(_ text: Swift.String) {
            var bytes: [Swift.UInt8] = []
            bytes.reserveCapacity(text.utf8.count)
            for byte in text.utf8 {
                if byte == Self.newline, bytes.last == Self.carriageReturn {
                    _ = bytes.popLast()
                }
                bytes.append(byte)
            }
            self.rest = bytes[...]
        }
    }
}

extension Environment.Dotenv.Reader {

    internal mutating func record() throws(Environment.Dotenv.Error) -> (key: Swift.String, value: Swift.String)? {
        while true {
            skipSpace()
            switch rest.first {
            case nil:
                return nil

            case Self.newline:
                rest = rest.dropFirst()
                line += 1

            case Self.hash:
                skipLine()

            default:
                let opening = line
                skipExport()
                let key = try key(opening: opening)
                return (key, try value(opening: opening))
            }
        }
    }
}

extension Environment.Dotenv.Reader {

    private mutating func key(opening: Swift.Int) throws(Environment.Dotenv.Error) -> Swift.String {
        guard let first = rest.first, Self.isKeyStart(first) else {
            throw .invalidKey(line: opening)
        }
        let key = rest.prefix(while: Self.isKeyContinuation)
        rest = rest.dropFirst(key.count)
        skipSpace()
        guard rest.popFirst() == Self.equals else {
            throw .missingSeparator(line: opening)
        }
        return Swift.String(decoding: key, as: Swift.UTF8.self)
    }

    private mutating func value(opening: Swift.Int) throws(Environment.Dotenv.Error) -> Swift.String {
        skipSpace()
        let value: Swift.String
        switch rest.first {
        case Self.doubleQuote:
            value = try escaped(opening: opening)

        case Self.singleQuote:
            value = try literal(opening: opening)

        default:
            return unquoted()
        }
        skipSpace()
        switch rest.first {
        case nil, Self.newline:
            break

        case Self.hash:
            skipLine()

        default:
            throw .missingSeparator(line: line)
        }
        return value
    }

    private mutating func escaped(opening: Swift.Int) throws(Environment.Dotenv.Error) -> Swift.String {
        rest = rest.dropFirst()
        var value: [Swift.UInt8] = []
        while let byte = rest.popFirst() {
            switch byte {
            case Self.doubleQuote:
                return Swift.String(decoding: value, as: Swift.UTF8.self)

            case Self.backslash:
                switch rest.popFirst() {
                case 0x6E: value.append(Self.newline)
                case 0x72: value.append(Self.carriageReturn)
                case 0x74: value.append(Self.tab)
                case Self.backslash: value.append(Self.backslash)
                case Self.doubleQuote: value.append(Self.doubleQuote)
                case nil: throw .unterminatedQuote(line: opening)
                default: throw .invalidEscape(line: line)
                }

            case Self.newline:
                line += 1
                value.append(byte)

            default:
                value.append(byte)
            }
        }
        throw .unterminatedQuote(line: opening)
    }

    private mutating func literal(opening: Swift.Int) throws(Environment.Dotenv.Error) -> Swift.String {
        rest = rest.dropFirst()
        let value = rest.prefix { $0 != Self.singleQuote }
        for byte in value where byte == Self.newline {
            line += 1
        }
        rest = rest.dropFirst(value.count)
        guard rest.popFirst() != nil else {
            throw .unterminatedQuote(line: opening)
        }
        return Swift.String(decoding: value, as: Swift.UTF8.self)
    }

    private mutating func unquoted() -> Swift.String {
        var value = rest.prefix { $0 != Self.newline }
        rest = rest.dropFirst(value.count)
        while let last = value.last, Self.isSpace(last) {
            _ = value.popLast()
        }
        return Swift.String(decoding: value, as: Swift.UTF8.self)
    }
}

extension Environment.Dotenv.Reader {

    private mutating func skipSpace() {
        rest = rest.drop(while: Self.isSpace)
    }

    private mutating func skipLine() {
        rest = rest.drop { $0 != Self.newline }
    }

    private mutating func skipExport() {
        guard rest.starts(with: "export".utf8) else { return }
        let after = rest.dropFirst(6)
        guard let next = after.first, Self.isSpace(next) else { return }
        rest = after
        skipSpace()
    }
}

extension Environment.Dotenv.Reader {

    private static var tab: Swift.UInt8 { 0x09 }
    private static var newline: Swift.UInt8 { 0x0A }
    private static var carriageReturn: Swift.UInt8 { 0x0D }
    private static var space: Swift.UInt8 { 0x20 }
    private static var doubleQuote: Swift.UInt8 { 0x22 }
    private static var hash: Swift.UInt8 { 0x23 }
    private static var singleQuote: Swift.UInt8 { 0x27 }
    private static var equals: Swift.UInt8 { 0x3D }
    private static var backslash: Swift.UInt8 { 0x5C }

    private static func isSpace(_ byte: Swift.UInt8) -> Swift.Bool {
        byte == space || byte == tab
    }

    private static func isKeyStart(_ byte: Swift.UInt8) -> Swift.Bool {
        switch byte {
        case 0x41...0x5A, 0x61...0x7A, 0x5F: true
        default: false
        }
    }

    private static func isKeyContinuation(_ byte: Swift.UInt8) -> Swift.Bool {
        switch byte {
        case 0x30...0x39, 0x2D, 0x2E: true
        default: isKeyStart(byte)
        }
    }
}
