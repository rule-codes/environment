extension Environment {

    @TaskLocal
    @usableFromInline
    internal static var layer: Snapshot?
}

extension Environment {

    @frozen public struct Task {
        @usableFromInline
        internal init() {}
    }
}

extension Environment {

    public static var task: Task { Task() }
}

extension Environment.Task {

    public func read(_ name: Swift.String) -> Swift.String? {
        if let overlay = Environment.layer {
            if let value = overlay.values[name] {
                return value
            }
        }
        return Environment.read(name)
    }

    public func isSet(_ name: Swift.String) -> Bool {
        if let overlay = Environment.layer, overlay.values[name] != nil {
            return true
        }
        return Environment.read.isSet(name)
    }

    public func overlay() -> Environment.Snapshot? {
        Environment.layer
    }
}

#if !os(WASI)

    extension Environment.Task {

        public func all() -> [Swift.String: Swift.String] {
            var result = Environment.read.all()
            if let overlay = Environment.layer {
                for (key, value) in overlay.values {
                    result[key] = value
                }
            }
            return result
        }

        public func effective() -> Environment.Snapshot {
            var result = Environment.Snapshot.current()
            if let overlay = Environment.layer {
                for (key, value) in overlay.values {
                    result.values[key] = value
                }
            }
            return result
        }
    }

#endif

extension Environment {

    public static func overlay<R: Sendable, E: Swift.Error>(
        _ values: [Swift.String: Swift.String],
        perform body: () async throws(E) -> R
    ) async throws(E) -> R {

        let result: Result<R, E> = await $layer.withValue(
            Snapshot(values),
            operation: {
                do throws(E) {
                    return .success(try await body())
                } catch {
                    return .failure(error)
                }
            }
        )
        switch result {
        case .success(let value): return value
        case .failure(let error): throw error
        }
    }

    public static func overlay<R, E: Swift.Error>(
        _ values: [Swift.String: Swift.String],
        perform body: () throws(E) -> R
    ) throws(E) -> R {

        let result: Result<R, E> = $layer.withValue(
            Snapshot(values),
            operation: {
                do throws(E) {
                    return .success(try body())
                } catch {
                    return .failure(error)
                }
            }
        )
        switch result {
        case .success(let value): return value
        case .failure(let error): throw error
        }
    }
}

extension Environment.Task {

    public func read(_ name: Environment.Name) -> Swift.String? {
        read(name.description)
    }

    public func nonempty(_ name: Environment.Name) -> Swift.String? {
        guard let value = read(name), !value.isEmpty else { return nil }
        return value
    }
}

extension Environment.Task: Swift.Equatable {}
extension Environment.Task: Swift.Hashable {}
