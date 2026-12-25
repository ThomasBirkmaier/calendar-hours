public import HoursCore

/// The events behind the hours of an other calendar.
public struct OtherCalendarPage: Hashable, Sendable {
    /// The whole name of the calendar, which can be too long for the row of its hours.
    public let name: Slot<String>
    /// The days with events.
    public let days: Slot<[CalendarDay]>
    /// What stands for a period without an event.
    public let noEvents: String?
    /// The day that stands at the top while the week under the cursor is read, or nil without an
    /// event.
    ///
    /// It is the first one with events from this week on, so that a list longer than its space
    /// follows the strip. Behind the last event it is the last one.
    public let first: Day?

    /// Creates the page of a calendar.
    ///
    /// - Parameters:
    ///   - calendar: The calendar whose hours are open.
    ///   - unit: The length of the period whose events are shown.
    ///   - day: A day of this period. While the strip runs, it is the one under the cursor.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers, dates and times.
    init(
        _ calendar: CalendarID,
        in unit: Period.Unit,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let period = Period(unit, containing: day)
        // Only a period that has been read has a summary.
        let evaluation = facts.summary(of: period).flatMap { _ in facts.evaluation }
        let events = evaluation.map { $0.events(of: calendar, in: period) }
        name = facts.snapshot.flatMap { snapshot in
            let device = snapshot.calendars.first { $0.id == calendar }
            return Slot(device?.description.name, withheldBy: nil)
        }
        days = events.map { CalendarDay.all(of: $0, in: period, facts.moment, formats) }
        noEvents = events.content?.isEmpty == true ? Wording.Days.noEvents : nil
        let monday = Period(.week, containing: day).days.lowerBound
        let ids = days.content?.map(\.id) ?? []
        first = ids.first { $0 >= monday } ?? ids.last
    }
}
