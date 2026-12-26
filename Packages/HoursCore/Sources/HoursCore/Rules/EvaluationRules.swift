/// What the user has set about how events are evaluated, for the calendars of one device.
public struct EvaluationRules: Hashable, Sendable {
    /// The calendars that have a role.
    public let roles: [CalendarID: CalendarRole]
    /// The weekly targets.
    public let targets: WeeklyTargets

    /// The calendars whose events count nowhere, because the user has left them out.
    let leftOut: Set<CalendarID>
    /// Whether the user uses days on site.
    let countsDaysOnSite: Bool

    /// The figures that no missing calendar can change.
    private let known: Set<Figure>
    private let sicknesses: [TitleMeaning: EventTitle]
    private let holidays: [TitleMeaning: EventTitle]

    /// Whether there can be an attendance rate: the user uses days on site, and no calendar that it
    /// needs is missing.
    var countsAttendance: Bool { countsDaysOnSite && knows(.attendance) }

    /// Creates the rules from what the user has set and the calendars that the device has.
    public init(_ settings: SettingsDocument, calendars: CalendarAssignment) {
        roles = calendars.roles
        leftOut = calendars.leftOut
        known = Set(Figure.allCases.filter(calendars.knows))
        targets = settings.weeklyTargets
        countsDaysOnSite = settings.daysOnSite != nil
        sicknesses = Self.byMeaning(settings.titles(in: .sickness))
        holidays = Self.byMeaning(settings.titles(in: .holidays))
    }

    private static func byMeaning(_ titles: Set<EventTitle>) -> [TitleMeaning: EventTitle] {
        titles.reduce(into: [:]) { $0[$1.meaning] = $1 }
    }

    /// Returns whether a figure is certain, whatever calendar is missing.
    public func knows(_ figure: Figure) -> Bool {
        known.contains(figure)
    }

    /// Returns whether there are holidays among some events and none of them is non-working yet, so
    /// that no holiday lowers the target hours.
    public func needsHolidays(among events: some Sequence<CalendarEvent>) -> Bool {
        var isAny = false
        for event in events where isCandidate(event, for: .holidays) {
            guard !holidays.isEmpty else { return true }
            guard !isSelected(event, in: .holidays) else { return false }
            isAny = true
        }
        return isAny
    }

    /// Returns the titles that the user has selected for a list, each by what it means.
    func titles(in list: TitleList) -> [TitleMeaning: EventTitle] {
        switch list {
        case .sickness: sicknesses
        case .holidays: holidays
        }
    }

    /// Returns whether an event is one of those whose titles a list is made of.
    func isCandidate(_ event: CalendarEvent, for list: TitleList) -> Bool {
        // A frame can ask this about all events, and only few of them take whole days.
        guard event.isAllDay else { return false }
        return switch (list, roles[event.calendar]) {
        case (.sickness, .work), (.holidays, .holidays): true
        default: false
        }
    }

    /// Returns why the days of an all-day event are off, or nil when they are not.
    func dayOff(for event: CalendarEvent) -> DayOff? {
        let reason: DayOff.Reason? =
            if roles[event.calendar] == .vacation {
                .vacation
            } else if isSelected(event, in: .sickness) {
                .sickness
            } else if isSelected(event, in: .holidays) {
                .holiday
            } else {
                nil
            }
        return reason.map { DayOff(reason: $0, title: event.title) }
    }

    private func isSelected(_ event: CalendarEvent, in list: TitleList) -> Bool {
        isCandidate(event, for: list) && titles(in: list)[event.title.meaning] != nil
    }
}
