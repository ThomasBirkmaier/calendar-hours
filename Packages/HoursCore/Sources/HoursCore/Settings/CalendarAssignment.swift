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

    private let names: [CalendarID: Set<CalendarDescription>]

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
    /// A role belongs to the calendar with its title and account. When this device has no account
    /// with that title, the role belongs to the only calendar with the title. So several devices
    /// can have set the role of the same calendar: the one under its own account counts, and
    /// without one, the role in which the others agree.
    public init(_ settings: SettingsDocument, calendars: [DeviceCalendar]) {
        let assigned = settings.assignedCalendars
        let accounts = Set(calendars.map(\.description.account))
        let byDescription = Self.unique(calendars, by: \.description)
        let byTitle = Self.unique(calendars, by: \.description.title)
        var found: [CalendarDescription: DeviceCalendar] = [:]
        for name in settings.decidedCalendars {
            found[name] =
                accounts.contains(name.account) ? byDescription[name] : byTitle[name.title]
        }
        let reached = Dictionary(grouping: found, by: \.value)
        let chosen: [CalendarID: CalendarRole] = reached.reduce(into: [:]) { chosen, entry in
            let calendar = entry.key
            let others = Set(entry.value.compactMap { assigned[$0.key] })
            chosen[calendar.id] =
                assigned[calendar.description] ?? (others.count == 1 ? others.first : nil)
        }
        names = reached.reduce(into: [:]) { $0[$1.key.id] = Set($1.value.map(\.key)) }
        roles = chosen
        missing = assigned.filter { name, role in found[name].flatMap { chosen[$0.id] } != role }
    }

    /// Returns the elements that share their key with no other one.
    private static func unique<Key: Hashable, Element>(
        _ elements: some Sequence<Element>,
        by key: (Element) -> Key,
    ) -> [Key: Element] {
        Dictionary(grouping: elements, by: key).compactMapValues { $0.count == 1 ? $0.first : nil }
    }

    /// Returns the names under which the settings know a calendar of the device, at least its own.
    func names(of calendar: DeviceCalendar) -> Set<CalendarDescription> {
        names[calendar.id, default: [calendar.description]]
    }
}
