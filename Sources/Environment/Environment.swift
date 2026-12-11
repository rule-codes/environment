internal import Synchronization

@frozen public enum Environment {}

extension Environment {

    internal static let lock = Mutex<Void>(())
}
