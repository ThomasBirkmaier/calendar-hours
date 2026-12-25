import HoursCore
import HoursScreen

extension HomeFigures {
    /// Returns the name of the week, the month or the year that the figures tell of.
    func name(of unit: Period.Unit) -> PeriodName {
        switch unit {
        case .week: week.name
        case .month: month.name
        case .year: year.name
        }
    }
}
