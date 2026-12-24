import HoursDevice

/// A place in memory, on a device or as the copy that a device has of the account of the user.
///
/// Like the account of the system, a copy replaces the one of another device as a whole.
final class FakeStorage: SharedStorage {
    /// How often something was to be kept.
    private(set) var writes = 0
    /// How often the place was asked to take part in the exchange.
    private(set) var synchronizations = 0
    /// Whether the place gives nothing and keeps nothing, like the account of a device without one.
    var isClosed: Bool
    /// Runs right before a value is kept.
    var beforeWrite: (() -> Void)?
    /// Runs right after a value was kept.
    var afterWrite: (() -> Void)?

    private var values: [String: Any] = [:]
    private let (arrivals, arrive) = AsyncStream.makeStream(of: Void.self)

    init(isClosed: Bool = false) {
        self.isClosed = isClosed
    }

    func object(forKey name: String) -> Any? {
        isClosed ? nil : values[name]
    }

    func set(_ value: Any?, forKey name: String) {
        writes += 1
        beforeWrite?()
        if !isClosed { values[name] = value }
        afterWrite?()
    }

    func synchronize() -> Bool {
        synchronizations += 1
        return true
    }

    func changes() -> AsyncStream<Void> {
        arrive.yield()
        return arrivals
    }

    /// Replaces the copy of another device by this one.
    func replace(_ other: FakeStorage) {
        other.values = values
        other.arrive.yield()
    }

    deinit {
        arrive.finish()
    }
}
