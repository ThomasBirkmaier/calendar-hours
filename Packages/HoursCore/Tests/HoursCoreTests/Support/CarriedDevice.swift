import Foundation
import HoursCore

/// A device whose settings iCloud carries to other ones.
///
/// It does what the store of the settings in `HoursDevice` does, so that the rule for a deletion
/// can be tried in thousands of histories without a device.
struct CarriedDevice {
    /// How far its clock is ahead, in milliseconds.
    private let clockError: Int

    /// The settings that the app shows.
    private(set) var document = SettingsDocument()
    /// What the device has stored.
    private(set) var storage = StoredValues()
    /// The copy that the device has of the account of the user.
    private(set) var copy = StoredValues()
    /// How often something was handed over to iCloud.
    private(set) var writes = 0

    private var unsent: Set<StoredValues.Name> = []
    private var seen: [StoredValues.Name: Int] = [:]

    init(clockError: Int = 0) {
        self.clockError = clockError
    }

    /// Changes the settings at a time that the clock of the device shows with its error.
    mutating func change(at time: Int, _ edit: (inout SettingsDocument, Date) -> Void) {
        var settings =
            document
            .merged(with: storage.document.merged(with: copy.document))
        edit(&settings, Date(timeIntervalSince1970: Double(time + clockError) / 1_000))
        keep(settings)
    }

    /// Exchanges some of the values with iCloud, and takes over what has arrived.
    ///
    /// - Parameters:
    ///   - account: The account of the user.
    ///   - names: The values that get through, in this order.
    ///   - wins: Says whether the value of this device replaces one of another device that it has
    ///     not seen yet.
    mutating func exchange(
        with account: inout CloudAccount,
        _ names: [StoredValues.Name] = StoredValues.Name.allCases,
        wins: () -> Bool,
    ) {
        for name in names {
            let isNew = account.changes[name] != seen[name]
            if unsent.contains(name), !isNew || wins() {
                account.take(name, from: copy)
            } else if isNew {
                copy.take(name, from: account.values)
            }
            unsent.remove(name)
            seen[name] = account.changes[name]
        }
        keep(document)
    }

    /// Merges settings with all that is there, and brings the result to every place.
    private mutating func keep(_ changed: SettingsDocument) {
        let (kept, received) = (storage.document, copy.document)
        let settings = changed.merged(with: document).merged(with: kept).merged(with: received)
        if settings != kept { _ = storage.keep(settings) }
        if settings != received {
            unsent.formUnion(copy.keep(settings))
            writes += 1
        }
        document = settings
    }
}
