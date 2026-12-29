import HoursCore

/// What the choice of the calendars for a role is made from.
struct CalendarChoices {
    private let role: CalendarRole
    private let calendars: [DeviceCalendar]
    private let assignment: CalendarAssignment
    private let missing: [CalendarDescription]
    private let evidence: [CalendarID: CalendarEvidence]
    /// The names that more than one calendar has.
    private let sharedNames: Set<String>

    /// The choice of no calendar, which is chosen as long as none has the role.
    private var noCalendar: CalendarChoice {
        let chosen = calendars.filter { assignment.roles[$0.id] == role }
        return CalendarChoice(
            id: .noCalendar,
            name: Wording.Calendars.noCalendar,
            account: nil,
            week: [],
            evidence: nil,
            state: missing.isEmpty && chosen.isEmpty ? .chosen : .open,
            change: .all(missing.map(SettingsChange.release) + chosen.map(release)),
        )
    }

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
        evidence = CalendarEvidence.all(
            in: snapshot.events,
            clock: snapshot.clock,
            today: today,
        )
        sharedNames = (missing + calendars.map(\.description)).sharedNames
    }

    /// Returns all choices in their order, or nothing when no calendar can have the role.
    ///
    /// A calendar with another role is not among them, because it would lose that one. Nobody needs
    /// a calendar for days off or for commutes, so these roles can also go to none. Without a work
    /// calendar there are no figures.
    func all(_ formats: Formats) -> [CalendarChoice] {
        let free = calendars.filter { [role, nil].contains(assignment.roles[$0.id]) }
        let choices =
            missing.map(choice)
            + CalendarEvidence.sorted(free, for: role, by: evidence)
            .map { choice($0, formats) }
        return choices.isEmpty || role == .work ? choices : choices + [noCalendar]
    }

    /// Returns what takes the role away from a calendar of the device.
    private func release(_ calendar: DeviceCalendar) -> SettingsChange {
        .role(RoleChange(role: nil, calendar: calendar, calendars: calendars))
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

    private func choice(_ calendar: DeviceCalendar, _ formats: Formats) -> CalendarChoice {
        CalendarChoice(
            id: .device(calendar.id),
            name: calendar.description.name,
            account: account(of: calendar.description),
            week: role.isTimed ? evidence[calendar.id]?.week ?? [] : [],
            evidence: evidence[calendar.id]?.words(for: role, formats),
            state: assignment.roles[calendar.id] == role ? .chosen : .open,
            change: change(of: calendar),
        )
    }

    private func account(of calendar: CalendarDescription) -> String? {
        sharedNames.contains(calendar.name) ? calendar.account : nil
    }

    /// Returns what a tap on a calendar of the device changes.
    ///
    /// It takes the place of the missing calendars with the role whose account is on this device.
    /// They have often only got another name, and otherwise the figures would stay away although
    /// another calendar is chosen. One in an account that is not here can be on another device,
    /// where the tap would take it away unseen.
    private func change(of calendar: DeviceCalendar) -> SettingsChange {
        guard assignment.roles[calendar.id] != role else { return release(calendar) }
        let change = RoleChange(role: role, calendar: calendar, calendars: calendars)
        let accounts = Set(calendars.map(\.description.account))
        let replaced = missing.filter { accounts.contains($0.account) }
        return .all(replaced.map(SettingsChange.release) + [.role(change)])
    }
}
