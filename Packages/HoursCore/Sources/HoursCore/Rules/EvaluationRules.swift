/// What the user has set about how events are evaluated.
public struct EvaluationRules: Hashable, Sendable {
    /// The calendars that hold the working time, the commutes and the sick days.
    public var workCalendars: Set<CalendarID> = []
    /// The calendars whose all-day events are vacation.
    public var vacationCalendars: Set<CalendarID> = []
    /// The calendars whose all-day events are holidays.
    public var holidayCalendars: Set<CalendarID> = []
    /// The titles in a work calendar that mean commute time.
    public var commuteTitles: Set<EventTitle> = []
    /// The titles of all-day events in a work calendar that mean sickness.
    public var sickTitles: Set<EventTitle> = []
    /// The titles of the holidays on which no work has to be done.
    public var nonWorkingHolidays: Set<EventTitle> = []
    /// The weekly targets.
    public var targets = WeeklyTargets()

    /// Creates rules in which no calendar, title or target is set.
    public init() {}

    /// Creates the rules from what the user has set and the calendars that the device has.
    public init(_ settings: SettingsDocument, calendars: CalendarAssignment) {
        workCalendars = calendars.calendars(for: .work)
        vacationCalendars = calendars.calendars(for: .vacation)
        holidayCalendars = calendars.calendars(for: .holidays)
        commuteTitles = settings.titles(in: .commute)
        sickTitles = settings.titles(in: .sickness)
        nonWorkingHolidays = settings.titles(in: .holidays)
        targets = settings.weeklyTargets
    }
}

extension EvaluationRules {
    /// Returns whether a calendar has none of the roles, so that only its hours are added up.
    func isOther(_ calendar: CalendarID) -> Bool {
        ![workCalendars, vacationCalendars, holidayCalendars].contains { $0.contains(calendar) }
    }

    /// Returns why the days of an all-day event are off, or nil when they are not.
    func dayOff(for event: CalendarEvent) -> DayOff? {
        let isHoliday = holidayCalendars.contains(event.calendar)
        if isHoliday, nonWorkingHolidays.contains(event.title) {
            return DayOff(reason: .holiday, title: event.title)
        }
        let isWork = workCalendars.contains(event.calendar)
        if isWork, sickTitles.contains(event.title) {
            return DayOff(reason: .sickness, title: event.title)
        }
        let isVacation = vacationCalendars.contains(event.calendar)
        return isVacation ? DayOff(reason: .vacation, title: event.title) : nil
    }
}
