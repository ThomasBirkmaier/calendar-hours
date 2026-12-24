/// What the user has set about how events are evaluated, for the calendars of one device.
public struct EvaluationRules: Hashable, Sendable {
    /// The calendars that have a role.
    public let roles: [CalendarID: CalendarRole]
    /// The weekly targets.
    public let targets: WeeklyTargets

    private let commuteTitles: Set<TitleMeaning>
    private let sickTitles: Set<TitleMeaning>
    private let nonWorkingHolidays: Set<TitleMeaning>

    /// Creates the rules from what the user has set and the calendars that the device has.
    public init(_ settings: SettingsDocument, calendars: CalendarAssignment) {
        roles = calendars.roles
        targets = settings.weeklyTargets
        commuteTitles = Set(settings.titles(in: .commute).map(\.meaning))
        sickTitles = Set(settings.titles(in: .sickness).map(\.meaning))
        nonWorkingHolidays = Set(settings.titles(in: .holidays).map(\.meaning))
    }

    /// Returns whether a timed event of a work calendar is a commute.
    func isCommute(_ event: CalendarEvent) -> Bool {
        commuteTitles.contains(event.title.meaning)
    }

    /// Returns why the days of an all-day event are off, or nil when they are not.
    func dayOff(for event: CalendarEvent) -> DayOff? {
        let reason: DayOff.Reason? =
            switch roles[event.calendar] {
            case .work: sickTitles.contains(event.title.meaning) ? .sickness : nil
            case .holidays: nonWorkingHolidays.contains(event.title.meaning) ? .holiday : nil
            case .vacation: .vacation
            case nil: nil
            }
        return reason.map { DayOff(reason: $0, title: event.title) }
    }
}
