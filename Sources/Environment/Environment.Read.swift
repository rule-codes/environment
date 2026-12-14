internal import Synchronization

#if os(WASI)
    internal import ISO_9899
#else
    internal import Kernel
    internal import ISO_9899_String
#endif

extension Environment {

    @frozen public struct Read: Sendable {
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
                    guard let value = Windows.Kernel.Environment.get(name) else { return nil }
                #else
                    guard let value = unsafe POSIX.Kernel.Environment.get(name) else { return nil }
                #endif
                return Swift.String(value.view)
            }
        }

        public func all() -> [Swift.String: Swift.String] {
            Environment.lock.withLock { _ in
                var result: [Swift.String: Swift.String] = [:]
                #if os(Windows)
                    guard var entries = Windows.Kernel.Environment.entries() else {
                        return result
                    }
                #else
                    var entries = POSIX.Kernel.Environment.entries()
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
                    Windows.Kernel.Environment.get(name) != nil
                #else
                    unsafe (POSIX.Kernel.Environment.get(name) != nil)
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
                unsafe codeUnits.span.withUnsafeBufferPointer { buffer in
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
