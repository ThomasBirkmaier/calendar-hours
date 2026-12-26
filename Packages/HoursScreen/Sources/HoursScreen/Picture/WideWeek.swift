/// The figure of the week in a wide window, and its days below it, which always stand there.
struct WideWeek {
    /// The foot of the figure and the size of its text.
    let figure: Double
    let size: Double
    /// The middle of the bar of the days on site.
    let line: Double
    /// The upper edge of the first day.
    let top: Double
    /// The height of all days together, which is the same for every week.
    let height: Double
    /// The least height of a day.
    private let leastDay: Double

    /// The foot of the words above the days on site.
    var headline: Double { figure - size * Design.Rest.digit + Design.Standing.words }
    /// The lower edge of the last day.
    var bottom: Double { top + height }

    /// Creates the week of an arrangement.
    ///
    /// Where the days have their most height, a part of the space left over goes above the figure.
    ///
    /// - Parameters:
    ///   - design: The numbers of the arrangement.
    ///   - leaf: Where it stands from left to right.
    ///   - end: The upper edge of what stands below the days.
    ///   - growth: How far everything has grown with the height, from 0 to 1.
    ///   - tallness: How far the figure and the days have grown once more, from 0 to 1.
    init(
        _ design: any Design.Wide.Type,
        in leaf: Leaf,
        until end: Double,
        grown growth: Double,
        _ tallness: Double,
    ) {
        let space = leaf.right - leaf.share - leaf.gap - leaf.left - Design.Standing.besideFigure
        size = min(
            design.figure.value(at: growth) + design.tallFigure * tallness,
            max(space, 0) / Design.Figure.hours,
        )
        let highest = design.head.value(at: growth) + size * Design.Rest.digit
        let head = design.times.value(at: growth) + Design.DayScale.foot
        let most = design.day.value(at: tallness) * Double(Design.Open.workingDays)
        let last = end - design.daysFoot.value(at: growth)
        figure = highest + max(last - highest - head - most, 0) * design.air
        line = figure + design.line.value(at: growth)
        top = figure + head
        height = min(last - top, most)
        leastDay = design.leastDay
    }

    /// Returns the rows of some days, of which one can be there only in part.
    func rows(of days: Double) -> DayRows {
        let row = max(height / days, leastDay)
        let block = (row * Design.Standing.block).clamped(to: Design.Standing.blocks)
        return DayRows(top: top, row: row, block: block)
    }
}
