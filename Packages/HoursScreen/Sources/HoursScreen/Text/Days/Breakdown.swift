public import HoursCore

/// What an opened figure is made of.
///
/// The picture shows the same and takes its texts from here. The whole of it is what VoiceOver
/// reads and what stands on the screen when the text is too large for the picture.
public enum Breakdown: Hashable, Sendable {
    /// The days of a week with their hours.
    case days(Slot<[DayRow]>)
    /// The weeks of a month or the months of a year with their hours.
    case parts(Slot<[PeriodPart]>)
    /// The weekdays behind an attendance rate or the on-site goal and, for a year, the rates of
    /// its months.
    case attendance(days: Slot<[AttendanceDay]>, months: Slot<[PeriodPart]>)
    /// The events of an other calendar.
    case calendar(OtherCalendarPage)

    /// Creates what is behind the open figure, or nil when none is open.
    ///
    /// - Parameters:
    ///   - open: What is open.
    ///   - day: The day that says which week, month and year the figures tell of.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers, dates and times.
    public init?(
        of open: Place.Open?,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        guard let open else { return nil }
        let period = Period(open.unit, containing: day)
        switch open {
        case .hours(.week): self = .days(DayRow.all(in: period, facts, formats))
        case .hours: self = .parts(PeriodPart.hours(of: period, at: day, facts, formats))
        // The goal belongs to a month and counts the same days as its rate.
        case .attendance, .remaining:
            self = .attendance(
                days: AttendanceDay.all(in: period, facts, formats),
                months: period.unit == .year
                    ? PeriodPart.rates(of: period, at: day, facts, formats) : .nothing,
            )
        case .other(let calendar, _):
            self = .calendar(OtherCalendarPage(calendar, in: period, facts, formats))
        case .others, .settings, .rules: return nil
        }
    }
}
