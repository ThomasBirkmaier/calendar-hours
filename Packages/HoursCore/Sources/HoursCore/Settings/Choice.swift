import Foundation

/// What the user chose for a setting, and when.
struct Choice: Codable, Hashable, Sendable {
    private static let millisecondsInSecond = 1_000.0

    /// The chosen value as a text, or nil when the user took the choice back.
    let value: String?
    /// When the user made the choice, in milliseconds since 1970.
    private let changed: Int

    /// Orders choices by their time and puts a removal before every text, even an empty one.
    private var order: (Int, String) {
        (changed, value.map { "=\($0)" } ?? "")
    }

    /// Creates a choice that the user made at a time.
    ///
    /// A choice is always later than the one it replaces, even when the clock of this device is
    /// behind the clock of the device that the replaced one comes from.
    init(_ value: String?, at time: Date, replacing known: Self?) {
        self.value = value
        let now = Int((time.timeIntervalSince1970 * Self.millisecondsInSecond).rounded())
        changed = known.map { max(now, $0.changed &+ 1) } ?? now
    }

    /// Returns the choice that the user made later.
    ///
    /// Of two choices from the same moment, it does not matter which one wins, only that every
    /// device lets the same one win. The text decides then.
    func merged(with other: Self) -> Self {
        order < other.order ? other : self
    }
}
