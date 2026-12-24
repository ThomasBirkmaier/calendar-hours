public import Foundation

/// A value of a setting with the time at which the user chose it.
public struct Stamped<Value: Codable & Hashable & Sendable>: Codable, Hashable, Sendable {
    /// The chosen value.
    public let value: Value
    /// When the user chose the value.
    public let changed: Date

    /// Creates a value that the user chose at a time.
    public init(_ value: Value, changed: Date) {
        self.value = value
        self.changed = changed
    }

    /// Returns the value that the user chose later.
    ///
    /// Of two values from the same moment, it does not matter which one wins, only that every
    /// device lets the same one win. The text of the value decides then.
    func merged(with other: Self) -> Self {
        let isOtherLater =
            (changed, String(describing: value))
            < (other.changed, String(describing: other.value))
        return isOtherLater ? other : self
    }
}
