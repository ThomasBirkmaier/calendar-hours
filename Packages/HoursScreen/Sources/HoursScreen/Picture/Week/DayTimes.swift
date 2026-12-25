import HoursCore

/// One day of the week above the strip, with its events by the time of day.
struct DayTimes: Hashable {
    /// The hours of the day and what it is, which the strip shows as well.
    let entry: WeekColumn.Entry
    /// The day.
    let day: Day
    /// Work, without what several events cover twice.
    let blocks: [EventBlock]
    /// The ways to work and back, from when to when.
    let commutes: [ClosedRange<Double>]
    /// Why the day is off, in ever shorter forms, or nothing when it is not.
    let dayOff: [String]
    /// What stands in the row of a day that is not off and holds no event, in ever shorter forms,
    /// or nothing for any other day.
    let noEvents: [String]
    /// Whether the day has a row in the opened week.
    let hasRow: Bool

    /// All times at which something begins or ends.
    var times: [ClosedRange<Double>] { blocks.map(\.times) + commutes }

    /// Creates the day from what the calendars say about it.
    init(
        _ record: DayRecord,
        _ entry: WeekColumn.Entry,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let text = DayText(record, facts)
        let parts = [false, true]
            .map { isCommute in
                EventBlock.all(
                    record.events.filter { $0.isCommute == isCommute },
                    on: record.day,
                    facts.moment.clock,
                    formats,
                )
            }
        self.entry = entry
        day = record.day
        blocks = parts[0]
        commutes = parts[1].map(\.times)
        dayOff = text.dayOff.map { EventBlock.shortened($0.title) } ?? []
        hasRow = record.hasRow
        noEvents = record.hasRow ? text.noEvents.map { [$0, Wording.Days.noEvents] } ?? [] : []
    }
}
