public import HoursCore

/// One day with its events, above what is open.
public struct DayPage: Hashable, Sendable {
    /// The date, such as “Monday, 12 October”.
    public let name: String
    /// Why the day is off, or nil when it is not.
    public let dayOff: DayOffText?
    /// The work events and commutes that touch the day, from morning to evening.
    public let events: Slot<[EventText]>
    /// What stands for a day that is not off and holds no event.
    public let noEvents: String?

    /// Creates the page of a day.
    public init(of day: Day, _ facts: Facts, _ formats: Formats) {
        let days = facts.records(of: day...day)
            .map { records in records.map { DayText($0, facts, formats) } }
        name = formats.dates.spokenWithWeekday(day)
        dayOff = days.content?.first?.dayOff
        events = days.map { $0.flatMap(\.events) }
        noEvents = days.content?.first?.noEvents
    }
}
