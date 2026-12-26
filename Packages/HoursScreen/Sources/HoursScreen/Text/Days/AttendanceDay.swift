public import HoursCore

/// A weekday behind an attendance rate or behind the remaining on-site days.
public struct AttendanceDay: Hashable, Sendable, Identifiable {
    /// The day.
    public let id: Day
    /// The date, such as “Mon 12 Oct”.
    public let name: String
    /// The number of the day in its month, such as “12”.
    public let number: String
    /// Whether it is today.
    public let isToday: Bool
    /// What the day is: “On site”, “Home”, “Off”, “Nothing planned” or “Not recorded”.
    public let kind: String
    /// Why the day counts as off, or nil when it does not.
    public let dayOff: DayOffText?
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does.
    public let step: Step

    /// Creates a day behind the rate of a period of a length, or nil when it has no kind.
    private init?(
        _ record: DayRecord,
        behindRateOf unit: Period.Unit,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let day = DayText(record, facts)
        guard let dayKind = day.kind else { return nil }
        id = record.day
        name = formats.dates.dateWithWeekday(record.day)
        number = formats.dates.number(record.day.numberInMonth)
        isToday = record.day == facts.moment.today
        kind = dayKind.name
        // A day off with a commute counts as a day on site and nothing else.
        dayOff = dayKind == .recorded(.dayOff) ? day.dayOff : nil
        spoken = Wording.sentence(
            formats.dates.spokenWithWeekday(record.day),
            [kind.lowercased(), dayOff?.spoken],
        )
        step = Step(to: record.day, behindRateOf: unit)
    }

    /// Returns all weekdays of a period.
    static func all(in period: Period, _ facts: Facts, _ formats: Formats) -> Slot<[Self]> {
        facts.records(of: period.days, for: .attendance)
            .map { records in
                records.compactMap { record in
                    Self(record, behindRateOf: period.unit, facts, formats)
                }
            }
    }
}
