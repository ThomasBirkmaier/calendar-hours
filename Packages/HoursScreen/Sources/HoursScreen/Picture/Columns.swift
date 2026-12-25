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

    /// Creates the columns of a leaf.
    ///
    /// For somebody who does not use days on site, theirs lies beyond the edge of the screen
    /// together with the hairline, and the hours have all the room up to the margin.
    ///
    /// - Parameters:
    ///   - leaf: Where they stand.
    ///   - part: How far the days on site are open, from 0 to 1.
    ///   - onSite: How much room they have.
    init(in leaf: Leaf, open part: Double, onSite: Double) {
        self.onSite = onSite
        left = leaf.left
        right = leaf.right
        let closed = right - leaf.share
        let open = left + leaf.opened.share
        let start = closed.mixed(with: open, part)
        let end = start - leaf.gap.mixed(with: leaf.opened.gap, part)
        let away = (leaf.edge - closed + leaf.gap.half) * (1 - onSite)
        // Beside open days on site the hairline has less far to go: the hours stay before it.
        hours = min(right.mixed(with: end, onSite), end + away)
        line = (closed - leaf.gap.half).mixed(with: open - leaf.opened.line, part) + away
        share = start + away
        shareEnd = right + away
    }
}
