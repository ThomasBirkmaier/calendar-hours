public import HoursCore

/// A day of the week with its hours, as the opened week shows it.
public struct DayRow: Hashable, Sendable, Identifiable {
    /// The day.
    public let id: Day
    /// The weekday, such as “Mon”.
    public let weekday: String
    /// The number of the day in its month, such as “12”.
    public let number: String
    /// Whether it is today.
    public let isToday: Bool
    /// The actual hours, such as “6.75”.
    public let hours: Slot<String>
    /// Where the work was done, “On site” or “Home”, or nil when no work or commute says so.
    public let kind: String?
    /// Why the day is off, or nil when it is not.
    public let dayOff: DayOffText?
    /// What stands for a day that is not off and holds no event.
    public let noEvents: String?
    /// The sentence that VoiceOver speaks, with all events of the day.
    public let spoken: String
    /// What a tap on the day does, or a key where the days always stand: it reads the next event
    /// there, and an event takes a click itself.
    public let step: Step
    /// Whether the events of the day are on show.
    public let isOpen: Bool

    /// What stands in the place of the hours: the hours, a dash for none or while a cause withholds
    /// them, or nil as long as they are on their way.
    public var text: String? {
        if case .withheld = hours { Wording.noFigure } else { hours.text }
    }

    private init(
        _ day: Day,
        _ state: OpenState,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let calendar = state.standingDays?.calendar
        // Only the work makes a day one on site or off.
        let record = calendar == nil ? facts.records(of: day...day).content?.first : nil
        let known = record.map { DayText($0, facts) }
        let held = facts.events(of: calendar, on: day).content ?? []
        let worked = facts.hours(of: calendar, on: day...day).map(formats.hours.hoursOfDay)
        id = day
        weekday = day.weekday.shortName
        number = formats.dates.number(day.numberInMonth)
        isToday = day == facts.moment.today
        hours = worked
        let places = [DayKind.recorded(.onSite), .recorded(.atHome)]
        kind = known?.kind.flatMap { places.contains($0) ? $0.name : nil }
        dayOff = known?.dayOff
        noEvents = known?.noEvents
        let nothing = calendar != nil && held.isEmpty ? Wording.Days.noEvents : noEvents
        let statements = [
            calendar.flatMap { facts.name(of: $0).content },
            worked.spoken(formats.spoken, nothing: nil), kind?.lowercased(), dayOff?.spoken,
            nothing?.lowercased(),
        ]
        let events: [String?] =
            EventText.all(held, on: day, facts.moment.clock, formats).map(\.spoken)
        spoken = Wording.sentence(
            formats.dates.spokenWithWeekday(day),
            statements + events,
        )
        let isRead = state.standingDays != nil && !held.isEmpty
        step =
            isRead
            ? .nextEvent(last: DayEvent(day: day, position: held.count - 1)) : .day(day)
        isOpen = day == state.shownDay
    }

    /// Returns the rows of a week: Monday to Friday, and a day at the weekend when it holds an
    /// event.
    ///
    /// Where the days always stand, they do so also while a cause withholds the work.
    static func all(
        in week: Period,
        _ state: OpenState,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]> {
        let rows = facts.rows(in: week, of: state.standingDays?.calendar)
        let days: Slot<[Day]> =
            if case .withheld = rows, state.standingDays != nil {
                .known(week.days.filter(\.weekday.isWorkingDay))
            } else {
                rows
            }
        return days.map { $0.map { Self($0, state, facts, formats) } }
    }
}
