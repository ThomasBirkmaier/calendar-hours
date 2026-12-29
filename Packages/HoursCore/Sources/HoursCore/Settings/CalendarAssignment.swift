/// The calendars of this device that have a role in the settings or are left out there.
public struct CalendarAssignment: Hashable, Sendable {
    /// The calendars of the device with their roles.
    public let roles: [CalendarID: CalendarRole]
    /// The calendars that have a role but cannot be found, or not without doubt, on the device.
    public let missing: [CalendarDescription: CalendarRole]
    /// The calendars of the device that the user has left out.
    ///
    /// None of them has a role. No figure depends on them, so one that cannot be found is not
    /// missing. Two with the same title in the same account are left out together.
    public let leftOut: Set<CalendarID>

    /// The names under which each calendar of the device has a role in the settings, and under nil
    /// those that find none.
    private let names: [CalendarDescription?: Set<CalendarDescription>]
    /// The names under which the settings leave a calendar out or show it again, and under nil
    /// those that find none.
    ///
    /// They stay apart from those of the roles. Otherwise a role would pass to a namesake in
    /// another account that the user has only left out.
    private let namesLeavingOut: [CalendarDescription?: Set<CalendarDescription>]

    /// Whether the user has given at least one calendar the role work, on whichever device.
    public var hasChosenWork: Bool {
        roles.values.contains(.work) || missing.values.contains(.work)
    }

    /// Finds the calendars of the settings among the calendars of the device.
    ///
    /// A role belongs to the calendar with its title and account. When this device has no account
    /// with that title, the role belongs to the only calendar with the title. So several devices
    /// can have set the role of the same calendar: the one under its own account counts, and
    /// without one, the role in which the others agree. The same holds for a calendar that is left
    /// out. There the one under its own account also counts when it shows the calendar again.
    ///
    /// Two calendars with the same title in the same account are one for the settings.
    public init(_ settings: SettingsDocument, calendars: [DeviceCalendar]) {
        let known = Set(calendars.map(\.description))
        let accounts = Set(known.map(\.account))
        let byTitle = Dictionary(grouping: known, by: \.title)
        let find: (CalendarDescription) -> CalendarDescription? = { name in
            guard !accounts.contains(name.account) else { return known.contains(name) ? name : nil }
            let namesakes = byTitle[name.title, default: []]
            return namesakes.count == 1 ? namesakes.first : nil
        }

        let assigned = settings.assignedCalendars
        let found = Dictionary(grouping: assigned.keys, by: find).mapValues(Set.init)
        let chosen = known.reduce(into: [CalendarDescription: CalendarRole]()) { chosen, name in
            let others = Set(found[name, default: []].compactMap { assigned[$0] })
            chosen[name] = assigned[name] ?? (others.count == 1 ? others.first : nil)
        }
        names = found
        roles = calendars.reduce(into: [:]) { $0[$1.id] = chosen[$1.description] }
        missing = assigned.filter { name, role in
            guard let calendar = find(name) else {
                // Under another account it can be one of several namesakes. It is the one that has
                // got the same role here.
                return accounts.contains(name.account)
                    || !byTitle[name.title, default: []].contains { assigned[$0] == role }
            }
            return chosen[calendar] != role
        }

        let choices = settings.leftOutChoices
        let hiding = Dictionary(grouping: choices.keys, by: find).mapValues(Set.init)
        let hidden = calendars.filter { calendar in
            let others = Set(hiding[calendar.description, default: []].map { choices[$0] })
            let isHidden = choices[calendar.description] ?? (others == [true])
            return isHidden && chosen[calendar.description] == nil
        }
        namesLeavingOut = hiding
        leftOut = Set(hidden.map(\.id))
    }

    /// Returns whether a figure is certain: a work calendar is chosen, and none that the figure
    /// needs is missing.
    func knows(_ figure: Figure) -> Bool {
        hasChosenWork && figure.roles.isDisjoint(with: missing.values)
    }

    /// Returns the name of a calendar of the device and every other one under which it has a role
    /// in the settings.
    ///
    /// A name that no longer has a role stays out: it can belong to a namesake that only another
    /// device has.
    func names(of calendar: DeviceCalendar) -> Set<CalendarDescription> {
        names[calendar.description, default: []].union([calendar.description])
    }

    /// Returns the name of a calendar of the device and every other one under which the settings
    /// leave it out or show it again.
    func namesLeavingOut(_ calendar: DeviceCalendar) -> Set<CalendarDescription> {
        namesLeavingOut[calendar.description, default: []].union([calendar.description])
    }
}
