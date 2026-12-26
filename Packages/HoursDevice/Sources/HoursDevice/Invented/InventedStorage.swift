public import HoursCore

/// A place in memory for the settings, for previews and UI tests.
///
/// It ends with the process.
public final class InventedStorage: SharedStorage {
    private var values: [String: Any] = [:]

    /// Creates an empty place.
    public init() {
        // Everything is set later.
    }

    /// Creates the place with settings, so that nothing has to be set first.
    ///
    /// - Throws: `EncodingError` when the settings cannot be written.
    public init(_ settings: SettingsDocument) throws {
        try keep(settings)
    }

    /// Returns the value with a name, or nil when there is none.
    public func object(forKey name: String) -> Any? {
        values[name]
    }

    /// Keeps a value under a name in place of the one that was there.
    public func set(_ value: Any?, forKey name: String) {
        values[name] = value
    }

    /// Removes the value with a name, if there is one.
    public func removeObject(forKey name: String) {
        values[name] = nil
    }

    /// Does nothing, because there are no other devices.
    public func synchronize() -> Bool {
        true
    }

    /// Returns a stream with nothing but the value at its start.
    public func changes() -> AsyncStream<Void> {
        AsyncStream { $0.yield() }
    }

    deinit {
        // Nothing has to be given back.
    }
}
