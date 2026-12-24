public import Foundation
import HoursCore

extension Screen {
    /// Returns what a tap at a point of the strip asks for, or nil when it means no week.
    ///
    /// In the grid of days behind an attendance rate it means a day, everywhere else a week.
    public func tappedStep(at point: CGPoint, _ moment: Date) -> Step? {
        guard let week = tappedWeek(at: point.x, moment) else { return nil }
        let weekday: Weekday? =
            switch place.open {
            case .attendance, .remaining: scale(at: moment).weekday(at: point.y)
            default: nil
            }
        guard let weekday else { return .visit(week: week) }
        let day = Weeks.week(week).days.lowerBound.advanced(by: weekday.rawValue)
        return Step(to: day, behindRateOf: place.unit)
    }
}

extension StripScale {
    /// Returns the weekday whose row in the grid of days lies at a height, or nil beside the grid.
    func weekday(at height: Double) -> Weekday? {
        let rowsBelow = Int(((base - height) / row).rounded(.down))
        return Weekday(rawValue: Design.Open.workingDays - 1 - rowsBelow)
            .flatMap { $0.isWorkingDay ? $0 : nil }
    }
}
