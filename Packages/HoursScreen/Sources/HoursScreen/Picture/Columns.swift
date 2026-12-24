/// The columns above the strip: the hours on the left and the days on site on the right.
public struct Columns: Hashable, Sendable {
    /// Where the names and the hours begin.
    public let left: Double
    /// Where the hours end.
    public let hours: Double
    /// The upright hairline between both.
    public let line: Double
    /// Where the days on site begin.
    public let share: Double
    /// Where the days on site end.
    public let right: Double

    /// Creates the columns in a width, with the days on site closed or open or on the way, from 0
    /// to 1.
    init(width: Double, open part: Double) {
        typealias Widths = Design.Columns
        let growth = width.part(of: Design.Strip.screens)
        left = Widths.margin
        right = width - Widths.margin
        let closed = right - Widths.share.value(at: growth)
        let open = left + Widths.hoursOfDays.value(at: growth)
        let gap = Widths.gap.value(at: growth)
        share = closed.mixed(with: open, part)
        hours = share - gap.mixed(with: Widths.gapOfDays.value(at: growth), part)
        line = (closed - gap.half).mixed(with: open - Widths.lineOfDays, part)
    }
}
