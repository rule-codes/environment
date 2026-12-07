#if Dependency
    import Foundation

    enum Fixture {
        static func url(_ string: String) -> URL? { URL(string: string) }
        static func file(_ path: String) -> URL { URL(fileURLWithPath: path) }
        static func string(_ url: URL) -> String { url.absoluteString }

        struct Failure: Swift.Error {
            let reason: String
        }

        static func example() throws(Failure) -> URL {
            let file = FileManager.default.temporaryDirectory
                .appendingPathComponent("environment-dependencies-\(UUID().uuidString).env")
            do {
                try Data("APP_SECRET=\"deadbeefdeadbeefdeadbeefdeadbeef\"\nBASE_URL=\"http://localhost:8080\"\n".utf8)
                    .write(to: file)
            } catch {
                throw Failure(reason: "\(error)")
            }
            return file
        }

        static func remove(_ url: URL) {
            // swift-linter:disable:next try optional
            // REASON: cleanup of a temporary file; a failed delete leaves only residue and must not fail the test.
            try? FileManager.default.removeItem(at: url)
        }
    }
#endif
