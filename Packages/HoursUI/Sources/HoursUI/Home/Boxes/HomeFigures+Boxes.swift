import HoursCore
import HoursScreen

extension HomeFigures {
    /// Returns the hours of the period of a length.
    func hours(of unit: Period.Unit) -> HoursFigure {
        switch unit {
        case .week: week.hours
        case .month: month.hours
        case .year: year.hours
        }
    }

    /// Returns the days on site that have a box of their own beside these hours, or nil without
    /// any.
    func rate(of unit: Period.Unit) -> RateFigure? {
        switch unit {
        case .week: hasDaysOnSite ? week.onSite?.rate : nil
        case .month: onSite(beside: month)?.rate
        case .year: onSite(beside: year)?.rate
        }
    }
}
