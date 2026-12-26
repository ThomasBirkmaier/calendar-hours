import HoursCore

/// The titles behind the hours of an other calendar or of the work, each with its own hours.
public struct OtherCalendarPage: Hashable, Sendable {
    /// The whole name of the calendar, which can be too long for the row of its hours, or the word
    /// for the work.
    public let name: Slot<String>
    /// The titles, the one with the most hours first.
    public let titles: Slot<[TitleRow]>
    /// What stands for a period without an event.
    public let noEvents: String?
    /// Hours as wide as those of most titles become, such as “88.88”.
    ///
    /// The day of a title ends before the room that they need, so that the days stand below one
    /// another. It gives way only to wider hours beside it.
    public let widestHours: String

    /// Creates the page of a calendar or of the work.
    ///
    /// - Parameters:
    ///   - calendar: The calendar whose hours are open, or nil for the work.
    ///   - title: The title whose events are open, or nil.
    ///   - unit: The length of the period whose events are shown.
    ///   - day: A day of this period. While the strip runs, it is the one under the cursor.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers, dates and times.
    init(
        _ calendar: CalendarID?,
        showing title: EventTitle?,
        in unit: Period.Unit,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let period = Period(unit, containing: day)
        // Only a period that has been read has a summary.
        let evaluation = facts.summary(of: period).flatMap { _ in facts.evaluation }
        titles = evaluation.map { evaluation in
            TitleRow.all(
                evaluation.titles(of: calendar, in: period),
                showing: title,
                in: period,
                facts.moment,
                formats,
            )
        }
        name = calendar.map(facts.name) ?? .known(Wording.Calendars.kind(of: .work))
        noEvents = titles.content?.isEmpty == true ? Wording.Days.noEvents : nil
        widestHours = formats.hours.hoursOfDay(Design.Events.widestHours)
    }
}
