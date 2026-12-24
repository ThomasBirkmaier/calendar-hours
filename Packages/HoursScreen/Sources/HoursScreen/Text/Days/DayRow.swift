import HoursCore

/// A day of the opened week.
public struct DayRow: Hashable, Sendable {
    /// The letter in the block of the day as long as the week is closed, such as “M”.
    public let letter: String
    /// The weekday, such as “Mon”.
    public let weekday: String
    /// The number of the day in its month, such as “12”.
    public let number: String
    /// Whether it is today.
    public let isToday: Bool
    /// The actual hours, such as “6.75”, or a dash.
    public let hours: String
    /// Whether the day has no actual hours, so that their place steps back.
    public let isEmpty: Bool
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

    private init(_ record: DayRecord, _ facts: Facts, _ formats: Formats) {
        let day = DayText(record, facts)
        let worked = formats.hours.hoursOfDay(record.actual)
        weekday = record.day.weekday.shortName
        letter = String(weekday.prefix(1))
        number = formats.dates.number(record.day.numberInMonth)
        isToday = record.day == facts.moment.today
        isEmpty = record.actual == .zero
        hours = isEmpty ? Wording.Days.noFigure : worked
        kind = day.kind.flatMap { [.onSite, .home].contains($0) ? $0.name : nil }
        dayOff = day.dayOff
        noEvents = day.noEvents
        let statements = [
            isEmpty ? nil : formats.spoken(hours: worked), kind?.lowercased(), dayOff?.spoken,
            noEvents?.lowercased(),
        ]
        let events: [String?] = EventText.all(on: record, facts.moment.clock, formats)
            .map(\.spoken)
        spoken = Wording.sentence(
            formats.dates.spokenWithWeekday(record.day),
            statements + events,
        )
        step = .day(record.day)
    }

    /// Returns the rows of a week: Monday to Friday, and a day at the weekend when it holds an
    /// event.
    static func all(in week: Period, _ facts: Facts, _ formats: Formats) -> Slot<[Self]> {
        facts.records(of: week.days)
            .map { records in
                records.filter { $0.day.weekday.isWorkingDay || !$0.events.isEmpty }
                    .map { Self($0, facts, formats) }
            }
    }
}
