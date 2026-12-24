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
        let record = facts.records(of: day...day).flatMap { Slot($0.first, withheldBy: nil) }
        let text = record.map { DayText($0, facts) }.content
        name = formats.dates.spokenWithWeekday(day)
        dayOff = text?.dayOff
        events = record.map { EventText.all(on: $0, facts.moment.clock, formats) }
        noEvents = text?.noEvents
    }
}
