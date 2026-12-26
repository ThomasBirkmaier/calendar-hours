import Foundation
public import HoursCore
import os

/// What a place holds under the name of the settings.
enum StoredDocument {
    /// Nothing yet.
    case missing
    /// The settings.
    case settings(SettingsDocument)
    /// Something else, or settings that are damaged.
    case unreadable(Any)
}

extension KeyValueStorage {
    /// The name of the settings.
    ///
    /// Every version of the app reads the form that stands under it. Another form needs another
    /// name, or two versions of the app would replace the settings of each other without end.
    private static var settingsName: String { "settings" }
    /// The name of what stood in the place of the settings and was not readable.
    private static var unreadableName: String { "settings-unreadable" }
    /// The name of the time at which the user last deleted all settings.
    ///
    /// iCloud carries each name on its own. So a device that comes back late can replace the
    /// settings there by older ones, but this time stays and ends them.
    private static var deletedName: String { "settings-deleted" }

    /// What stands under the name of the settings.
    var storedDocument: StoredDocument {
        guard let value = object(forKey: Self.settingsName) else { return .missing }
        guard let data = value as? Data, let settings = try? SettingsDocument(stored: data) else {
            return .unreadable(value)
        }
        return .settings(settings)
    }

    /// When the user last deleted all settings, or nil when this place knows of no deletion.
    var deleted: Int? { object(forKey: Self.deletedName) as? Int }

    /// Whether something that is not readable stands here beside the time of a deletion.
    ///
    /// It can hold names, and nobody can tell how old it is, so it goes with the settings that the
    /// deletion has ended.
    var hasRemains: Bool {
        guard deleted != nil else { return false }
        if case .unreadable = storedDocument { return true }
        return object(forKey: Self.unreadableName) != nil
    }

    /// Replaces the settings.
    ///
    /// What stands in their place and is not readable is kept under a second name, but never where
    /// the settings have been deleted. The time of a deletion is written first: from then on,
    /// nothing older that still stands here has an effect. It is not written again, because in
    /// iCloud it could replace the later time of another device.
    ///
    /// - Throws: `EncodingError` when the settings cannot be written.
    func keep(_ settings: SettingsDocument) throws {
        let data = try settings.stored()
        if let end = settings.deleted {
            if end != deleted { set(end, forKey: Self.deletedName) }
            removeObject(forKey: Self.unreadableName)
        } else if case .unreadable(let value) = storedDocument {
            Logger.settings.error("What was not readable is kept under a second name.")
            set(value, forKey: Self.unreadableName)
        }
        set(data, forKey: Self.settingsName)
    }
}

extension SettingsDocument {
    /// Reads the settings that a device uses, without a change to one of the places.
    ///
    /// The widget reads them this way. While the app is closed, nothing takes over what arrives
    /// from the other devices, so the place on this device alone can hold old settings.
    ///
    /// - Parameters:
    ///   - device: The place on this device.
    ///   - account: The place that carries the settings to the other devices.
    public init(device: some KeyValueStorage, account: some KeyValueStorage) {
        self = Self(in: device).merged(with: Self(in: account))
    }

    /// Reads the settings that a place holds, without a change to the place.
    ///
    /// Without readable settings the document holds no choice, as at a first start. Beside the time
    /// of a deletion a place can hold older settings. They stay in this document, so that it
    /// differs from the merged one and the place is written anew.
    init(in storage: some KeyValueStorage) {
        switch storage.storedDocument {
        case .settings(let settings):
            self = settings
        case .missing:
            self.init()
        case .unreadable:
            Logger.settings.error("The stored settings are not readable.")
            self.init()
        }
        deleted = storage.deleted
    }
}
