import HoursCore

/// What a place holds of the settings: two values, each under a name of its own.
///
/// iCloud carries each of them alone. So a place can hold the time of a deletion beside settings
/// that are older.
struct StoredValues {
    /// The names.
    enum Name: CaseIterable {
        case settings
        case deleted
    }

    private var settings = SettingsDocument()
    private var deleted: Int?

    /// What a device reads there.
    var document: SettingsDocument {
        var read = settings
        read.deleted = deleted
        return read
    }

    /// Replaces a value by the one of another place.
    mutating func take(_ name: Name, from other: Self) {
        switch name {
        case .settings: settings = other.settings
        case .deleted: deleted = other.deleted
        }
    }

    /// Keeps a document and returns the names whose values are written.
    mutating func keep(_ document: SettingsDocument) -> Set<Name> {
        let isNew = document.deleted != deleted
        deleted = document.deleted
        settings = document
        settings.deleted = nil
        return isNew ? [.deleted, .settings] : [.settings]
    }
}
