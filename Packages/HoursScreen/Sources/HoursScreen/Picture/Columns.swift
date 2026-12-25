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
    /// How far they fade in their place for somebody who does not use them, and no longer leave
    /// over the edge of the screen, from 0 to 1.
    private let fades: Double

    /// How much is seen of the days on site and of the hairline, from 0 to 1.
    public var seen: Double {
        onSite > 0 ? (onSite / fades).part(of: Design.Columns.seen) : 0
    }
}

extension Columns {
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
        let closed = leaf.right - leaf.share
        guard let opened = leaf.opened else {
            let room = onSite.part(of: Design.Columns.taken)
            self.init(
                left: leaf.left,
                hours: leaf.right.mixed(with: closed - leaf.gap, room),
                line: closed - leaf.gap.half,
                share: closed,
                shareEnd: leaf.right,
                right: leaf.right,
                onSite: onSite,
                fades: 1,
            )
            return
        }
        let open = leaf.left + opened.share
        let start = closed.mixed(with: open, part)
        let end = start - leaf.gap.mixed(with: opened.gap, part)
        let away = (opened.edge - closed + leaf.gap.half) * (1 - onSite)
        self.init(
            left: leaf.left,
            // Beside open days on site the hairline has less far to go: the hours stay before it.
            hours: min(leaf.right.mixed(with: end, onSite), end + away),
            line: (closed - leaf.gap.half).mixed(with: open - opened.line, part) + away,
            share: start + away,
            shareEnd: leaf.right + away,
            right: leaf.right,
            onSite: onSite,
            fades: 0,
        )
    }

    /// Returns the columns on the way to those on another leaf.
    func mixed(with other: Self, _ part: Double) -> Self {
        Self(
            left: left.mixed(with: other.left, part),
            hours: hours.mixed(with: other.hours, part),
            line: line.mixed(with: other.line, part),
            share: share.mixed(with: other.share, part),
            shareEnd: shareEnd.mixed(with: other.shareEnd, part),
            right: right.mixed(with: other.right, part),
            onSite: onSite,
            fades: fades.mixed(with: other.fades, part),
        )
    }
}
