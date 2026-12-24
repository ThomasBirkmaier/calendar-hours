import HoursCore

/// What the choice of the calendars for a role is made from.
struct CalendarChoices {
    private let role: CalendarRole
    private let calendars: [DeviceCalendar]
    private let assignment: CalendarAssignment
    private let missing: [CalendarDescription]
    private let suggested: [CalendarID: CalendarRole]
    private let evidence: [CalendarID: CalendarEvidence]
    /// The names that more than one calendar has.
    private let sharedNames: Set<String>

    init(
        for role: CalendarRole,
        _ settings: SettingsDocument,
        _ snapshot: Snapshot,
        today: Day,
    ) {
        self.role = role
        calendars = snapshot.calendars
        assignment = CalendarAssignment(settings, calendars: calendars)
        missing = assignment.missing.filter { $0.value == role }.keys
            .sorted { ($0.title, $0.account) < ($1.title, $1.account) }
        suggested = settings.suggestedRoles(for: calendars)
        evidence = CalendarEvidence.all(
            in: snapshot.events,
            clock: snapshot.clock,
            today: today,
        )
        let names = (missing + calendars.map(\.description)).map(\.name)
        sharedNames = Set(Dictionary(grouping: names) { $0 }.filter { $0.value.count > 1 }.keys)
    }

    /// Returns all choices in their order.
    func all(_ formats: Formats) -> [CalendarChoice] {
        let longest = evidence.values.flatMap(\.hoursOfDays).max() ?? .zero
        return missing.map(choice)
            + CalendarEvidence.sorted(calendars, for: role, by: evidence)
            .map { choice($0, longestDay: longest, formats) }
    }

    /// Returns the choice of a calendar that is missing.
    ///
    /// Without its identifier, only its role can be taken away.
    private func choice(_ calendar: CalendarDescription) -> CalendarChoice {
        CalendarChoice(
            id: .missing(calendar),
            name: calendar.name,
            account: account(of: calendar),
            week: [],
            evidence: SpokenText(Wording.Calendars.missing),
            state: .chosen,
            change: .release(calendar),
        )
    }

    private func choice(
        _ calendar: DeviceCalendar,
        longestDay: Duration,
        _ formats: Formats,
    ) -> CalendarChoice {
        let known = evidence[calendar.id]
        let hours = longestDay > .zero && role == .work ? known?.hoursOfDays : nil
        return CalendarChoice(
            id: .device(calendar.id),
            name: calendar.description.name,
            account: account(of: calendar.description),
            week: hours?.map { $0 / longestDay } ?? [],
            evidence: words(for: calendar.id, formats),
            state: state(of: calendar.id),
            change: change(of: calendar),
        )
    }

    private func account(of calendar: CalendarDescription) -> String? {
        sharedNames.contains(calendar.name) ? calendar.account : nil
    }

    private func state(of calendar: CalendarID) -> ChoiceState {
        if assignment.roles[calendar] == role { return .chosen }
        return suggested[calendar] == role ? .suggested : .open
    }

    /// Returns what a tap on a calendar of the device changes.
    ///
    /// It takes the place of the missing calendars with the role. They have often only got another
    /// name, and otherwise the figures would stay away although another calendar is chosen.
    private func change(of calendar: DeviceCalendar) -> SettingsChange {
        guard assignment.roles[calendar.id] != role else {
            return .role(RoleChange(role: nil, calendar: calendar, calendars: calendars))
        }
        let change = RoleChange(role: role, calendar: calendar, calendars: calendars)
        return .all(missing.map(SettingsChange.release) + [.role(change)])
    }

    /// Returns what speaks for a calendar, or against it when it would lose another role.
    private func words(for calendar: CalendarID, _ formats: Formats) -> SpokenText? {
        if let other = assignment.roles[calendar], other != role {
            return SpokenText(Wording.Calendars.used(for: other))
        }
        return evidence[calendar]?.words(for: role, formats)
    }
}
