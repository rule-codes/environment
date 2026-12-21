internal import Synchronization

@frozen public enum Environment {}

extension Environment {

    // SAFETY: the lock serialises getenv and setenv; the state is the process's environment, outside Swift, so no value can own it, and every caller is synchronous.
    internal static let lock = Mutex<Void>(())
}
