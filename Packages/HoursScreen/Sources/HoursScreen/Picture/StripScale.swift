public import Foundation

/// Where weeks and days lie on the strip at one moment.
public struct StripScale: Hashable, Sendable {
    /// Where the strip lies.
    let frame: CGRect
    /// The width of a week.
    let width: Double
    /// The place of the cursor.
    public let cursor: Double
    /// How far the strip has become a whole year at rest, from 0 to 1.
    private let year: Double
    /// The week under the cursor.
    private let week: Double
    /// The weeks that lie on the strip when it shows a whole year.
    private let weeksOfYear: ClosedRange<Int>
    /// The width of a week in a whole year.
    private let least: Double

    /// The line on which the columns stand.
    var base: Double { frame.maxY }
    /// The height of a row in the grid of days.
    var row: Double { (frame.height - Design.Column.gridHead) / Double(Design.Open.workingDays) }
    /// The weeks of which at least a part can be seen.
    var visible: ClosedRange<Int> { week(at: frame.minX)...week(at: frame.maxX) }

    /// Creates the scale.
    ///
    /// The year is the numbers of all weeks that touch the year on show. At rest they lie between
    /// the margins of the strip.
    init(_ pose: Pose, in frame: CGRect, year weeks: ClosedRange<Int>) {
        self.frame = frame
        week = pose.week
        weeksOfYear = weeks
        let space = Double(frame.width) - Design.Strip.margin - Design.Strip.margin
        least = (space / Double(weeks.count)).clamped(to: Design.Strip.weekInYear)
        width = exp(Self.widths(least).value(at: pose.zoom))
        year = pose.zoom.part(of: Pose.quarter...Pose.zooms.upperBound).eased
        // In weeks and months the strip runs under a cursor at rest; in a year the cursor runs.
        let middle = Double(weeks.lowerBound + weeks.upperBound).half
        cursor = frame.midX + (pose.week - middle) * least * year
    }

    /// Returns the widths of a week for each zoom, as powers, so that a pinch feels the same
    /// everywhere.
    private static func widths(_ least: Double) -> Steps {
        Steps([log(Design.Strip.week), log(Design.Strip.weekInQuarter), log(least)])
    }

    /// Returns the middle of a week.
    func middle(of number: Int) -> Double {
        cursor + (Double(number) - week) * width
    }

    /// Returns the week whose column lies at a point.
    func week(at point: Double) -> Int {
        Int((week + (point - cursor) / width).rounded())
    }

    /// Returns how much of a week is seen, from 0 to 1, because a whole year stands alone.
    func visibility(of number: Int) -> Double {
        weeksOfYear.contains(number) ? 1 : 1 - year
    }

    /// Returns the zoom at which a week has a width, or the nearest one that two fingers can reach.
    func zoom(forWidth width: Double) -> Double {
        let reached = width.clamped(to: least...Design.Strip.widestWeek)
        return Self.widths(least).place(of: log(reached))
    }
}
