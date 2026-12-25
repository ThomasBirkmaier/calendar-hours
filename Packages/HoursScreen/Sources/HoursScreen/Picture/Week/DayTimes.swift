import HoursCore

/// One day of the week above the strip, with its events by the time of day.
struct DayTimes: Hashable {
    /// The hours of the day and what it is, which the strip shows as well.
    let entry: WeekColumn.Entry
    /// The day.
    let day: Day
    /// All events that stand in its row, the earliest one first.
    let events: [CountedEvent]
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

    /// What tells the times of its events.
    private let clock: DayClock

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
        events = record.events
        clock = facts.moment.clock
        blocks = parts[0]
        commutes = parts[1].map(\.times)
        dayOff = text.dayOff.map { EventBlock.shortened($0.title) } ?? []
        hasRow = record.hasRow
        noEvents = record.hasRow && text.noEvents != nil ? facts.shorterNoWork : []
    }

    /// Creates the day of a calendar that has the row in place of the work.
    ///
    /// Nothing says of it whether it is off, or that it holds no event.
    init(
        _ day: Day,
        _ events: [CountedEvent],
        _ hours: Double,
        _ clock: DayClock,
        _ formats: Formats,
    ) {
        self.day = day
        self.events = events
        self.clock = clock
        entry = WeekColumn.Entry(
            weekday: day.weekday,
            hours: hours,
            kind: nil,
            countsDaysOnSite: false,
            isOff: false,
            isCertain: false,
        )
        blocks = EventBlock.all(events, on: day, clock, formats)
        (commutes, dayOff, noEvents) = ([], [], [])
        hasRow = day.weekday.isWorkingDay || !events.isEmpty
    }
}

extension DayTimes {
    /// Returns from when to when an event of its row goes in this day, or nil without one at the
    /// position.
    func times(of position: Int) -> ClosedRange<Double>? {
        guard events.indices.contains(position) else { return nil }
        return clock.hours(of: events[position].time, on: day)
    }

    /// Returns its events with their titles and times, in the same order.
    func texts(_ formats: Formats) -> [EventText] {
        EventText.all(events, on: day, clock, formats)
    }
}
