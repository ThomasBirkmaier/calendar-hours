public import Foundation
import HoursCore

extension Screen {
    /// Opens something, or closes it when it is open.
    ///
    /// Where the days of the week always stand, all calendars have a place of their own, and what
    /// opens the list in the column leads to the next of them. In a window with a title bar the
    /// settings have a window of their own.
    mutating func tap(_ target: Place.Open) {
        if room.hasTitleBar, case .settings(let question) = target {
            place.tapBeside(question)
        } else if room.arrangement.isWide, case .others = target {
            turnList()
        } else {
            // In a list the events of a day stand below its row and cover nothing.
            if !room.fits { place.hideDay() }
            place.tap(target, today: today, in: room.arrangement)
        }
    }

    /// Returns what a tap at a spot of the strip asks for, or nil when it means no week.
    ///
    /// In the grid of days behind an attendance rate it means a day, everywhere else a week.
    public func tappedStep(at spot: Spot, _ moment: Date) -> Step? {
        guard let week = tappedWeek(at: spot.left, moment) else { return nil }
        let weekday: Weekday? =
            switch place.open {
            case .attendance, .remaining: scale(at: moment).weekday(at: spot.top)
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
