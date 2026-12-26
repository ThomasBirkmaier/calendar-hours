/// The calendars of this device that have a role in the settings or are left out there.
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
    /// The calendars of the device that the user has left out.
    ///
    /// None of them has a role. No figure depends on them, so one that cannot be found is not
    /// missing. Two with the same title in the same account are left out together.
    public let leftOut: Set<CalendarID>

    /// The names under which the settings know the role of each calendar, and under nil those that
    /// find none.
    private let names: [CalendarID?: Set<CalendarDescription>]
    /// The names under which the settings leave a calendar out or show it again.
    ///
    /// They stay apart from those of the roles. Otherwise a role would pass to a namesake in
    /// another account that the user has only left out.
    private let namesLeavingOut: [CalendarID?: Set<CalendarDescription>]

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
    /// without one, the role in which the others agree. The same holds for a calendar that is left
    /// out. There the one under its own account also counts when it shows the calendar again.
    public init(_ settings: SettingsDocument, calendars: [DeviceCalendar]) {
        let accounts = Set(calendars.map(\.description.account))
        let byDescription = Self.unique(calendars, by: \.description)
        let byTitle = Self.unique(calendars, by: \.description.title)
        let find: (CalendarDescription) -> CalendarID? = { name in
            (accounts.contains(name.account) ? byDescription[name] : byTitle[name.title])?.id
        }

        let assigned = settings.assignedCalendars
        let deciding = Dictionary(grouping: settings.decidedCalendars, by: find).mapValues(Set.init)
        let chosen: [CalendarID: CalendarRole] = calendars.reduce(into: [:]) { chosen, calendar in
            guard let found = deciding[calendar.id] else { return }
            let others = Set(found.compactMap { assigned[$0] })
            chosen[calendar.id] =
                assigned[calendar.description] ?? (others.count == 1 ? others.first : nil)
        }
        names = deciding
        roles = chosen
        missing = assigned.filter { name, role in find(name).flatMap { chosen[$0] } != role }

        let choices = settings.leftOutChoices
        let hiding = Dictionary(grouping: choices.keys, by: find).mapValues(Set.init)
        let hidden = calendars.filter { calendar in
            let others = Set(hiding[calendar.id, default: []].map { choices[$0] })
            let isHidden = choices[calendar.description] ?? (others == [true])
            return isHidden && chosen[calendar.id] == nil
        }
        namesLeavingOut = hiding
        leftOut = Set(hidden.map(\.id))
    }

    /// Returns the elements that share their key with no other one.
    private static func unique<Key: Hashable, Element>(
        _ elements: some Sequence<Element>,
        by key: (Element) -> Key,
    ) -> [Key: Element] {
        Dictionary(grouping: elements, by: key).compactMapValues { $0.count == 1 ? $0.first : nil }
    }

    /// Returns the names under which the settings know the role of a calendar of the device, at
    /// least its own.
    func names(of calendar: DeviceCalendar) -> Set<CalendarDescription> {
        names[calendar.id, default: [calendar.description]]
    }

    /// Returns the name of a calendar of the device and every other one under which the settings
    /// leave it out or show it again.
    func namesLeavingOut(_ calendar: DeviceCalendar) -> Set<CalendarDescription> {
        namesLeavingOut[calendar.id, default: []].union([calendar.description])
    }
}
