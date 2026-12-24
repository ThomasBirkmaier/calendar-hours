import HoursCore

/// The events behind the hours of an other calendar.
public struct OtherCalendarPage: Hashable, Sendable {
    /// The whole name of the calendar, which can be too long for the row of its hours.
    public let name: Slot<String>
    /// The days with events.
    public let days: Slot<[CalendarDay]>
    /// What stands for a period without an event.
    public let noEvents: String?

    /// Creates the page of a calendar for a week, a month or a year.
    init(_ calendar: CalendarID, in period: Period, _ facts: Facts, _ formats: Formats) {
        // Only a period that has been read has a summary.
        let evaluation = facts.summary(of: period).flatMap { _ in facts.evaluation }
        let events = evaluation.map { $0.events(of: calendar, in: period) }
        name = facts.reading.flatMap { reading in
            let device = reading.snapshot.calendars.first { $0.id == calendar }
            return Slot(device?.description.title, withheldBy: reading.cause)
        }
        days = events.map { CalendarDay.all(of: $0, in: period, facts.moment.clock, formats) }
        noEvents = events.content?.isEmpty == true ? Wording.Days.noEvents : nil
    }
}
