internal import Synchronization

#if os(WASI)
    internal import ISO_9899
#else
    internal import Kernel
    internal import ISO_9899_String
    internal import String
#endif

extension Environment {

    @frozen public struct Read {
        @usableFromInline
        internal init() {}
    }
}

extension Environment {

    public static var read: Read { Read() }
}

#if os(WASI)

    extension Environment.Read {

        public func callAsFunction(_ name: Swift.String) -> Swift.String? {
            Environment.lock.withLock { _ -> Swift.String? in
                name.withCString { pointer in
                    guard let value = unsafe ISO.`9899`.Stdlib.Environment.get(pointer) else { return nil }
                    return unsafe Swift.String(cString: value)
                }
            }
        }

        public func isSet(_ name: Swift.String) -> Bool {
            Environment.lock.withLock { _ -> Bool in
                name.withCString { pointer in
                    unsafe (ISO.`9899`.Stdlib.Environment.get(pointer) != nil)
                }
            }
        }
    }

#else

    extension Environment.Read {

        public func callAsFunction(_ name: Swift.String) -> Swift.String? {
            Environment.lock.withLock { _ -> Swift.String? in
                #if os(Windows)
                    guard let value = Kernel.Environment.get(name) else { return nil }
                    return Swift.String(value.view)
                #else
                    name.withCString(encodedAs: UTF8.self) { pointer -> Swift.String? in
                        unsafe Kernel.Environment.get(pointer, string: { view in Swift.String(view) })
                    }
                #endif
            }
        }

        public func all() -> [Swift.String: Swift.String] {
            Environment.lock.withLock { _ in
                var result: [Swift.String: Swift.String] = [:]
                #if os(Windows)
                    guard var entries = Kernel.Environment.entries() else {
                        return result
                    }
                #else
                    var entries = Kernel.Environment.entries()
                #endif
                while let entry = entries.next() {
                    let name = Self.lossyDecoded(entry.name)
                    let value = Self.lossyDecoded(entry.value)
                    result[name] = value
                }
                return result
            }
        }

        public func isSet(_ name: Swift.String) -> Bool {
            Environment.lock.withLock { _ -> Bool in
                #if os(Windows)
                    Kernel.Environment.get(name) != nil
                #else
                    name.withCString(encodedAs: UTF8.self) { pointer in
                        unsafe Kernel.Environment.get(pointer, string: { _ in true }) ?? false
                    }
                #endif
            }
        }
    }

    extension Environment.Read {
        #if os(Windows)

            @inline(__always)
            fileprivate static func lossyDecoded(
                _ codeUnits: borrowing String::String.Borrowed
            ) -> Swift.String {
                codeUnits.span.withUnsafeBufferPointer { buffer in
                    unsafe Swift.String.lossy(platformNative: Array(buffer))
                }
            }
        #else

            @inline(__always)
            fileprivate static func lossyDecoded(
                _ codeUnits: Swift.Span<String::String.Char>
            ) -> Swift.String {
                codeUnits.withUnsafeBufferPointer { buffer in
                    unsafe Swift.String(decoding: buffer, as: UTF8.self)
                }
            }
        #endif
    }

#endif

extension Environment.Read {

    public func callAsFunction(_ name: Environment.Name) -> Swift.String? {
        self(name.description)
    }

    public func nonempty(_ name: Environment.Name) -> Swift.String? {
        guard let value = self(name), !value.isEmpty else { return nil }
        return value
    }
}

extension Environment.Read: Swift.Equatable {}
extension Environment.Read: Swift.Hashable {}
