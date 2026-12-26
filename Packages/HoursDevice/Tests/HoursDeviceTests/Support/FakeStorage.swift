import Foundation
import HoursDevice

/// A place in memory, on a device or as the copy that a device has of the account of the user.
///
/// Like the account of the system, the values of a copy replace those of another device, each one
/// as a whole.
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

    func removeObject(forKey name: String) {
        if !isClosed { values[name] = nil }
    }

    func synchronize() -> Bool {
        synchronizations += 1
        return true
    }

    func changes() -> AsyncStream<Void> {
        arrive.yield()
        return arrivals
    }

    /// Replaces the copy of another device by this one, or only its value with a name.
    func replace(_ other: FakeStorage, only name: String? = nil) {
        if let name { other.values[name] = values[name] } else { other.values = values }
        other.arrive.yield()
    }

    /// Returns whether a text stands in one of the values, under whatever name.
    func contains(_ text: String) -> Bool {
        values.values.contains { value in
            let written = (value as? Data).flatMap { String(bytes: $0, encoding: .utf8) }
            return (written ?? "\(value)").contains(text)
        }
    }

    deinit {
        arrive.finish()
    }
}
