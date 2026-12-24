public import HoursCore

/// What an opened figure is made of.
///
/// The picture shows the same. This is what VoiceOver reads and what stands on the screen when the
/// text is too large for the picture.
public enum Breakdown: Hashable, Sendable {
    /// The days of a week with their hours.
    case days(Slot<[DayRow]>)
    /// The weeks of a month or the months of a year with their hours.
    case parts(Slot<[PeriodPart]>)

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
        switch open {
        case .hours(.week):
            self = .days(DayRow.all(in: Period(.week, containing: day), facts, formats))
        case .hours(let unit):
            let period = Period(unit, containing: day)
            self = .parts(PeriodPart.hours(of: period, at: day, facts, formats))
        default: return nil
        }
    }
}
