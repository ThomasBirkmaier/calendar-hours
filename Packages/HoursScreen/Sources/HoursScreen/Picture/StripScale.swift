public import Foundation

/// Where weeks and days lie on the strip at one moment.
public struct StripScale: Hashable, Sendable {
    /// Where the strip lies.
    let frame: CGRect
    /// The width of a week.
    let width: Double
    /// The place of the cursor.
    public let cursor: Double
    /// The state of the picture that the scale belongs to.
    let pose: Pose
    /// The width of a week in a whole year.
    private let least: Double

    /// How far a whole year has the strip for itself, from 0 to 1.
    var year: Double { pose.year }

    /// The line on which the columns stand.
    var base: Double { frame.maxY }
    /// The height of a row in the grid of days.
    var row: Double { (frame.height - Design.Column.gridHead) / Double(Design.Open.workingDays) }
    /// The weeks of which at least a part can be seen.
    var visible: ClosedRange<Int> { week(at: frame.minX)...week(at: frame.maxX) }

    /// Creates the scale.
    ///
    /// The weeks of a whole year lie between the margins of the strip.
    init(_ pose: Pose, in frame: CGRect) {
        self.pose = pose
        self.frame = frame
        let space = Double(frame.width) - Design.Strip.margin - Design.Strip.margin
        let weeks = pose.lastWeek - pose.firstWeek + 1
        least = (space / weeks).clamped(to: Design.Strip.weekInYear)
        width = exp(Self.widths(least).value(at: pose.zoom))
        // In weeks and months the strip runs under a cursor at rest; in a year the cursor runs.
        let middle = (pose.firstWeek + pose.lastWeek).half
        cursor = frame.midX + (pose.week - middle) * least * pose.year
    }

    /// Returns the widths of a week for each zoom, as powers, so that a pinch feels the same
    /// everywhere.
    private static func widths(_ least: Double) -> Steps {
        Steps([log(Design.Strip.week), log(Design.Strip.weekInQuarter), log(least)])
    }

    /// Returns the middle of a week.
    func middle(of number: Int) -> Double {
        cursor + (Double(number) - pose.week) * width
    }

    /// Returns the week whose column lies at a point.
    func week(at point: Double) -> Int {
        Int((pose.week + (point - cursor) / width).rounded())
    }

    /// Returns how much of a week is seen, from 0 to 1, because a whole year stands alone.
    func visibility(of number: Int) -> Double {
        let inside = min(Double(number) - pose.firstWeek, pose.lastWeek - Double(number)) + 1
        return 1 - year * (1 - inside.clamped(to: 0...1))
    }

    /// Returns the zoom at which a week has a width, or the nearest one that two fingers can reach.
    func zoom(forWidth width: Double) -> Double {
        let reached = width.clamped(to: least...Design.Strip.widestWeek)
        return Self.widths(least).place(of: log(reached))
    }
}
