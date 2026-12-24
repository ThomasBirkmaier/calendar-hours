public import HoursCore
public import Observation

/// The settings of the user on this device, in step with those on the other devices.
///
/// Each device keeps its own document and trusts only that one. The Apple Account of the user is
/// nothing but a carrier: when two devices replace each other's document there, each of them still
/// has its own, merges it with what arrives and sends the result, until both have the same. Without
/// an account or a connection nothing arrives, and everything else stays the same.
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
    ///   - device: The place on this device, which the widget reads as well.
    ///   - account: The place that carries the settings to the other devices.
    public init(device: any KeyValueStorage, account: any SharedStorage) {
        self.device = device
        self.account = account
        document = SettingsDocument(in: device)
    }

    /// Changes the settings and sends them to the other devices.
    ///
    /// The change is made to everything that has reached this device. So it is later than all of
    /// that, even when the clock of another device is ahead.
    ///
    /// - Parameter edit: Makes the changes. When it throws, the settings stay as they are.
    /// - Throws: The error of `edit`, or `EncodingError` when the settings cannot be written.
    public func change(_ edit: (inout SettingsDocument) throws -> Void) throws {
        var settings = document.merged(with: .init(in: device)).merged(with: .init(in: account))
        try edit(&settings)
        // Until here, `edit` can have changed the settings itself, and others can have arrived.
        let kept = SettingsDocument(in: device)
        let received = SettingsDocument(in: account)
        settings = settings.merged(with: document).merged(with: kept).merged(with: received)
        // Writing what is there already would wake the other devices without need.
        if settings != kept { try device.keep(settings) }
        if settings != document { document = settings }
        if settings != received { try account.keep(settings) }
    }

    /// Exchanges the settings with the other devices now.
    ///
    /// The app calls it when it comes to the foreground.
    ///
    /// - Throws: `EncodingError` when the settings cannot be written.
    public func exchange() throws {
        account.synchronize()
        try change { _ in
            // Merging and writing is all that is due.
        }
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
