public import Foundation

/// A place that also carries its values to the other devices of the user.
public protocol SharedStorage: KeyValueStorage {
    /// Asks the place to take part in the exchange with the other devices now.
    @discardableResult
    func synchronize() -> Bool

    /// Returns a stream that says when values from another device may have arrived.
    ///
    /// It starts with a value, so that nothing gets lost that arrived before it listened.
    func changes() -> AsyncStream<Void>
}

extension NSUbiquitousKeyValueStore: SharedStorage {
    /// Returns a stream that says when values from another device may have arrived.
    public func changes() -> AsyncStream<Void> {
        NotificationCenter.default.signals(of: Self.didChangeExternallyNotification)
    }
}
