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
    public let shareEnd: Double
    /// The right margin, where everything ends that does not stand beside the days on site.
    public let right: Double
    /// How much room the days on site have beside the hours, from 0 to 1.
    let onSite: Double

    /// Creates the columns in a width.
    ///
    /// For somebody who does not use days on site, theirs lies beyond the right edge together with
    /// the hairline, and the hours have all the room up to the margin.
    ///
    /// - Parameters:
    ///   - width: The width of the screen.
    ///   - part: How far the days on site are open, from 0 to 1.
    ///   - onSite: How much room they have.
    init(width: Double, open part: Double, onSite: Double) {
        typealias Widths = Design.Columns
        self.onSite = onSite
        let growth = Design.Strip.growth(width)
        left = Widths.margin
        right = width - Widths.margin
        let closed = right - Widths.share.value(at: growth)
        let open = left + Widths.hoursOfDays.value(at: growth)
        let gap = Widths.gap.value(at: growth)
        let start = closed.mixed(with: open, part)
        let end = start - gap.mixed(with: Widths.gapOfDays.value(at: growth), part)
        let away = (width + Widths.beyond - closed + gap.half) * (1 - onSite)
        // Beside open days on site the hairline has less far to go: the hours stay before it.
        hours = min(right.mixed(with: end, onSite), end + away)
        line = (closed - gap.half).mixed(with: open - Widths.lineOfDays, part) + away
        share = start + away
        shareEnd = right + away
    }
}
