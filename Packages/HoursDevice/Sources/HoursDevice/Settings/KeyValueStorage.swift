public import Foundation

/// A place that keeps values under names, with the methods that such places of the system have.
public protocol KeyValueStorage {
    /// Returns the value with a name, or nil when there is none.
    func object(forKey name: String) -> Any?

    /// Keeps a value under a name in place of the one that was there.
    func set(_ value: Any?, forKey name: String)

    /// Removes the value with a name, if there is one.
    func removeObject(forKey name: String)
}

extension UserDefaults: KeyValueStorage {}
