import HoursDevice

/// The account of a device that is not signed in: it gives nothing and keeps nothing.
final class NoAccount: SharedStorage {
    func object(forKey _: String) -> Any? { nil }

    func set(_: Any?, forKey _: String) {
        // Nobody keeps it.
    }

    func removeObject(forKey _: String) {
        // Nothing is there.
    }

    func synchronize() -> Bool { false }

    func changes() -> AsyncStream<Void> { AsyncStream { $0.yield() } }

    deinit {
        // Nothing has to be given back.
    }
}
