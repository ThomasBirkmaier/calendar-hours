public import Foundation
import os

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
    ///
    /// The system also reports that the account has no room for a value. Whoever then exchanges the
    /// settings writes the same value again and gets the same report, without end.
    public func changes() -> AsyncStream<Void> {
        NotificationCenter.default.signals(of: Self.didChangeExternallyNotification) { report in
            let reason = report.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int
            guard reason == NSUbiquitousKeyValueStoreQuotaViolationChange else { return true }
            Logger.settings.error("The account has no room for the settings.")
            return false
        }
    }
}
