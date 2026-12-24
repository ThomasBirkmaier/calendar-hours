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
    /// What a tap does.
    public let step: Step
    /// Whether the events of the day are on show.
    public let isOpen: Bool

    private init(
        _ record: DayRecord,
        _ state: OpenState,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let day = DayText(record, facts)
        let worked = record.actual == .zero ? nil : formats.hours.hoursOfDay(record.actual)
        id = record.day
        weekday = record.day.weekday.shortName
        number = formats.dates.number(record.day.numberInMonth)
        isToday = record.day == facts.moment.today
        hours = Slot(worked, withheldBy: nil)
        let places = [DayKind.recorded(.onSite), .recorded(.atHome)]
        kind = day.kind.flatMap { places.contains($0) ? $0.name : nil }
        dayOff = day.dayOff
        noEvents = day.noEvents
        let statements = [
            worked.map(formats.spoken), kind?.lowercased(), dayOff?.spoken, noEvents?.lowercased(),
        ]
        let events: [String?] =
            EventText.all(record.events, on: record.day, facts.moment.clock, formats)
            .map(\.spoken)
        spoken = Wording.sentence(
            formats.dates.spokenWithWeekday(record.day),
            statements + events,
        )
        step = .day(record.day)
        isOpen = record.day == state.shownDay
    }

    /// Returns the rows of a week: Monday to Friday, and a day at the weekend when it holds an
    /// event.
    static func all(
        in week: Period,
        _ state: OpenState,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]> {
        facts.records(of: week.days)
            .map { records in
                records.filter { $0.day.weekday.isWorkingDay || !$0.events.isEmpty }
                    .map { Self($0, state, facts, formats) }
            }
    }
}
