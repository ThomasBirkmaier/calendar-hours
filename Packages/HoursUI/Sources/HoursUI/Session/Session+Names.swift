import HoursCore
import HoursScreen

extension Session {
    /// The name of the week, the month or the year that the strip frames, for those who hear it.
    var framed: String {
        let place = screen.place
        let name = name(of: Period(place.unit, containing: place.day))
        return [name.title, name.dates].compactMap(\.self).joined(separator: ", ")
    }

    /// Returns how a period is called on the screen.
    func name(of period: Period) -> PeriodName {
        PeriodName(period, today: screen.today, format: dates)
    }
}
