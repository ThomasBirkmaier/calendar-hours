public import HoursCore
public import Observation

/// The settings of the user on this device, in step with those on the other devices.
///
/// Each device keeps its own document and trusts only that one. The Apple Account of the user is
/// nothing but a carrier: when two devices replace each other's document there, each of them still
/// has its own, merges it with what arrives and sends the result, until both have the same. Without
/// an account or a connection nothing arrives, and everything else stays the same.
///
/// A deletion of all settings arrives the same way, as a time that ends every older choice.
///
/// Views observe `document` directly, so no view has to wait for a change or keep a copy.
@MainActor
@Observable
public final class SettingsStore {
    /// The settings.
    public private(set) var document: SettingsDocument

    private let device: any KeyValueStorage
    private let account: any SharedStorage

    /// Creates the store with the settings that this device holds.
    ///
    /// - Parameters:
    ///   - device: The place on this device.
    ///   - account: The place that carries the settings to the other devices.
    public init(device: any KeyValueStorage, account: any SharedStorage) {
        self.device = device
        self.account = account
        // Merged with nothing, the document no longer holds what a deletion has ended.
        document = SettingsDocument().merged(with: SettingsDocument(in: device))
    }

    /// Changes the settings and sends them to the other devices.
    ///
    /// The change is made to everything that has reached this device. So it is later than all of
    /// that, even when the clock of another device is ahead.
    ///
    /// Another change can be made inside `edit`, but not to the same setting: nothing says which of
    /// the two then counts.
    ///
    /// - Parameter edit: Makes the changes. When it throws, the settings stay as they are.
    /// - Throws: The error of `edit`, or `EncodingError` when the settings cannot be written.
    public func change(_ edit: (inout SettingsDocument) throws -> Void) throws {
        var settings = document.merged(with: SettingsDocument(device: device, account: account))
        try edit(&settings)
        try keep(settings)
    }

    /// Exchanges the settings with the other devices now.
    ///
    /// The app calls it when it comes to the foreground.
    ///
    /// - Throws: `EncodingError` when the settings cannot be written.
    public func exchange() throws {
        account.synchronize()
        try keep(document)
    }

    /// Merges settings with all that is there by now, and brings the result to every place.
    private func keep(_ changed: SettingsDocument) throws {
        let kept = SettingsDocument(in: device)
        let received = SettingsDocument(in: account)
        let settings = changed.merged(with: document).merged(with: kept).merged(with: received)
        // Writing what is there already would wake the other devices without need.
        if settings != kept || device.hasRemains { try device.keep(settings) }
        if settings != received || account.hasRemains { try account.keep(settings) }
        if settings != document { document = settings }
        // Whoever hears of these writes can answer with a change, which is on the device by now.
        let latest = SettingsDocument(in: device)
        if document != document.merged(with: latest) { try keep(latest) }
    }

    /// Takes over what the other devices send, until the task is cancelled.
    ///
    /// - Throws: `EncodingError` when the settings cannot be written.
    public func follow() async throws {
        for await _ in account.changes() {
            try exchange()
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
