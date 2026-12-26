/// What the user has set about how events are evaluated, for the calendars of one device.
public struct EvaluationRules: Hashable, Sendable {
    /// The calendars that have a role.
    public let roles: [CalendarID: CalendarRole]
    /// Which figures the calendars that were found are enough for.
    public let known: CalendarAssignment.Known
    /// The weekly targets.
    public let targets: WeeklyTargets

    /// The calendars whose events count nowhere, because the user has left them out.
    let leftOut: Set<CalendarID>
    /// Whether the user uses days on site.
    let countsDaysOnSite: Bool

    private let commutes: [TitleMeaning: EventTitle]
    private let sicknesses: [TitleMeaning: EventTitle]
    private let holidays: [TitleMeaning: EventTitle]

    /// Whether there can be an attendance rate: the user uses days on site, and no missing calendar
    /// could make days off.
    var countsAttendance: Bool { countsDaysOnSite && known == .everything }

    /// Whether there is a holiday calendar but no holiday is selected as non-working yet, so that
    /// no holiday lowers the target hours.
    public var needsHolidays: Bool {
        roles.values.contains(.holidays) && holidays.isEmpty
    }

    /// Creates the rules from what the user has set and the calendars that the device has.
    public init(_ settings: SettingsDocument, calendars: CalendarAssignment) {
        roles = calendars.roles
        leftOut = calendars.leftOut
        known = calendars.known
        targets = settings.weeklyTargets
        countsDaysOnSite = settings.daysOnSite != nil
        commutes = Self.byMeaning(settings.titles(in: .commute))
        sicknesses = Self.byMeaning(settings.titles(in: .sickness))
        holidays = Self.byMeaning(settings.titles(in: .holidays))
    }

    private static func byMeaning(_ titles: Set<EventTitle>) -> [TitleMeaning: EventTitle] {
        titles.reduce(into: [:]) { $0[$1.meaning] = $1 }
    }

    /// Returns the titles that the user has selected for a list, each by what it means.
    func titles(in list: TitleList) -> [TitleMeaning: EventTitle] {
        switch list {
        case .commute: commutes
        case .sickness: sicknesses
        case .holidays: holidays
        }
    }

    /// Returns whether an event is one of those whose titles a list is made of.
    func isCandidate(_ event: CalendarEvent, for list: TitleList) -> Bool {
        switch (list, roles[event.calendar]) {
        case (.commute, .work): !event.isAllDay
        case (.sickness, .work), (.holidays, .holidays): event.isAllDay
        default: false
        }
    }

    /// Returns whether an event is a commute.
    func isCommute(_ event: CalendarEvent) -> Bool {
        isSelected(event, in: .commute)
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
