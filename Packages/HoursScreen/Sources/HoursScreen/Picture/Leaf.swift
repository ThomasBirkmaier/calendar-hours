/// A part of the screen from left to right: hours on its left, days on site at its right end.
struct Leaf: Hashable {
    /// Where days on site go to and how much room they take there while they are open.
    struct Opened: Hashable {
        /// From the left edge to where they begin.
        let share: Double
        /// From the end of the hours to there.
        let gap: Double
        /// From the hairline to there.
        let line: Double
    }

    let left: Double
    let right: Double
    /// The width of the days on site.
    let share: Double
    /// From the end of the hours to there, with the hairline in the middle.
    let gap: Double
    /// How they stand while they are open.
    let opened: Opened
    /// The edge of the screen over which they leave when nobody uses them.
    let edge: Double
}

extension Leaf {
    /// Creates the leaf that takes the whole width of a screen or a window.
    init(across width: Double, in canvas: any Design.Canvas.Type) {
        typealias Widths = Design.Columns
        let growth = width.part(of: canvas.widths)
        let wider = max(width - canvas.widths.upperBound, 0) * canvas.wider
        self.init(
            left: Widths.margin,
            right: width - Widths.margin,
            share: Widths.share.value(at: growth) + min(wider, Widths.wider),
            gap: Widths.gap.value(at: growth),
            opened: Opened(
                share: Widths.hoursOfDays.value(at: growth),
                gap: Widths.gapOfDays.value(at: growth),
                line: Widths.lineOfDays,
            ),
            edge: width + Widths.beyond,
        )
    }
}
