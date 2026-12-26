public import Foundation
import HoursCore

extension Screen {
    /// Whether the strip shows the grid of days, or goes there.
    private var showsGrid: Bool {
        switch place.open {
        case .attendance, .remaining: true
        case .hours, .work, .others, .other, .settings, nil: false
        }
    }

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
        guard showsGrid, let day = scale(at: moment).day(of: week, at: spot.top)
        else { return .visit(week: week) }
        return Step(to: day, behindRateOf: place.unit)
    }

    /// Returns what a pointer reads at a spot of the strip, or nil when it says nothing there.
    ///
    /// The figures already tell of the week in the glass. Nothing is read while the weeks move,
    /// while something holds them and below the rules.
    public func pointed(at spot: Spot, _ moment: Date) -> Pointed? {
        guard held.isEmpty, !place.showsRules, let week = restingWeek(at: spot.left, moment)
        else { return nil }
        if showsGrid { return scale(at: moment).day(of: week, at: spot.top).map(Pointed.day) }
        return week == pose(at: moment).nearestWeek ? nil : .week(week)
    }
}

extension StripScale {
    /// Returns the day of a week whose row in the grid of days lies at a height, or nil beside the
    /// grid.
    func day(of week: Int, at height: Double) -> Day? {
        let rowsBelow = Int(((base - height) / row).rounded(.down))
        return Weekday(rawValue: Design.Open.workingDays - 1 - rowsBelow)
            .flatMap { $0.isWorkingDay ? $0 : nil }
            .map { Weeks.week(week).days.lowerBound.advanced(by: $0.rawValue) }
    }
}
