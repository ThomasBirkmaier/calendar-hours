import HoursCore

/// What the choice of the other calendars is made from.
struct OtherChoices {
    private let calendars: [DeviceCalendar]
    private let assignment: CalendarAssignment
    private let use: CalendarUse
    private let evidence: [CalendarID: CalendarEvidence]
    /// The names that more than one calendar has, whatever its role.
    private let sharedNames: Set<String>

    init(
        _ settings: SettingsDocument,
        _ snapshot: Snapshot,
        _ use: CalendarUse,
        today: Day,
    ) {
        calendars = snapshot.calendars
        assignment = CalendarAssignment(settings, calendars: calendars)
        self.use = use
        evidence = CalendarEvidence.all(
            in: snapshot.events,
            clock: snapshot.clock,
            today: today,
        )
        sharedNames = calendars.map(\.description).sharedNames
    }

    /// Returns the calendars that the settings offer, the one with the most hours in this year
    /// first.
    func all(_ formats: Formats) -> [CalendarChoice] {
        use.sorted(use.offered(among: calendars, in: assignment)).map { choice($0, formats) }
    }

    private func choice(_ calendar: DeviceCalendar, _ formats: Formats) -> CalendarChoice {
        let isLeftOut = assignment.leftOut.contains(calendar.id)
        let description = calendar.description
        // In January the weeks before this one belong to the last year, of which nothing is said.
        let isUsed = use.hours[calendar.id] != nil
        let change = OtherChange(
            calendar: calendar,
            calendars: calendars,
            isLeftOut: !isLeftOut,
        )
        return CalendarChoice(
            id: .device(calendar.id),
            name: description.name,
            account: sharedNames.contains(description.name) ? description.account : nil,
            week: isUsed ? evidence[calendar.id]?.week ?? [] : [],
            evidence: use.words(for: calendar.id, formats),
            state: isLeftOut ? .leftOut : .chosen,
            change: .other(change),
        )
    }
}
