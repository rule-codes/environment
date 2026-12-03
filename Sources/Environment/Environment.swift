internal import Synchronization

public enum Environment {}

extension Environment {

    internal static let lock = Mutex<Void>(())
}
