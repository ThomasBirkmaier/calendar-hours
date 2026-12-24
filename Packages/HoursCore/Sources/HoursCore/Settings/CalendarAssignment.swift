/// The calendars of this device that have a role in the settings.
public struct CalendarAssignment: Hashable, Sendable {
    /// Which figures the calendars that were found are enough for.
    public enum Known: Sendable {
        /// None, because no work calendar is chosen or one is missing.
        case nothing
        /// Only sums of events, because a missing calendar could make days off.
        case eventsOnly
        /// All.
        case everything
    }

    /// The calendars of the device with their roles.
    public let roles: [CalendarID: CalendarRole]
    /// The calendars that have a role but cannot be found, or not without doubt, on the device.
    public let missing: [CalendarDescription: CalendarRole]

    private let names: [CalendarID: CalendarDescription]

    /// Whether the user has given at least one calendar the role work, on whichever device.
    public var hasChosenWork: Bool {
        roles.values.contains(.work) || missing.values.contains(.work)
    }

    /// Which figures the calendars that were found are enough for.
    public var known: Known {
        guard hasChosenWork, !missing.values.contains(.work) else { return .nothing }
        return missing.isEmpty ? .everything : .eventsOnly
    }

    /// Finds the calendars of the settings among the calendars of the device.
    ///
    /// A calendar matches by its title and account. When this device has no account with that
    /// title, the title of the calendar decides, if it is unique among the calendars and settings
    /// that are left.
    public init(_ settings: SettingsDocument, calendars: [DeviceCalendar]) {
        let assigned = settings.assignedCalendars
        let decided = settings.decidedCalendars
        let own = calendars.filter { decided.contains($0.description) }
        let others = calendars.filter { !decided.contains($0.description) }
        let accounts = Set(calendars.map(\.description.account))
        let absent = decided.filter { !accounts.contains($0.account) }

        var found = Self.unique(own, by: \.description).mapValues(\.id)
        let byTitle = Self.unique(others, by: \.description.title)
        for (title, name) in Self.unique(absent, by: \.title) {
            found[name] = byTitle[title]?.id
        }
        names = found.reduce(into: [:]) { $0[$1.value] = $1.key }
        roles = found.reduce(into: [:]) { $0[$1.value] = assigned[$1.key] }
        missing = assigned.filter { found[$0.key] == nil }
    }

    /// Returns the elements that share their key with no other one.
    private static func unique<Key: Hashable, Element>(
        _ elements: some Sequence<Element>,
        by key: (Element) -> Key,
    ) -> [Key: Element] {
        Dictionary(grouping: elements, by: key).compactMapValues { $0.count == 1 ? $0.first : nil }
    }

    /// Returns the name under which the settings know a calendar of the device.
    ///
    /// A change of its role belongs under this name, so that it replaces the earlier choice also
    /// when another device made it.
    public func name(of calendar: DeviceCalendar) -> CalendarDescription {
        names[calendar.id] ?? calendar.description
    }
}
