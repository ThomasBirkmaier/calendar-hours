/// Draws one week of the strip: days as a column of hours, as a grid of days, or between both.
///
/// In a year of hours, all days of a week melt into one bar, unless a wide window has room for
/// them.
struct ColumnPicture {
    /// All days of the week in one form: as blocks or as one bar.
    struct Body {
        let marks: [Mark]
        /// How much is seen of it, from 0 to 1, as long as the other form is not gone.
        let seen: Double

        init(_ marks: [Mark], seen: Double) {
            self.marks = marks.map { $0.faded(to: seen) }
            self.seen = seen
        }
    }

    let column: WeekColumn
    let number: Int
    let scale: StripScale
    let nearness: Nearness
    /// How much of it is seen, from 0 to 1, because it may give way to another one.
    var seen = 1.0

    /// The middle of the week.
    var middle: Double { scale.middle(of: number) }
    /// How far a pointer reads the week, from 0 to 1.
    var pointer: Double { nearness.pointer(on: number) }
    /// The corners of the blocks in the column.
    var radius: Double { scale.columnRadius }

    /// The forms in which the days are seen now, what lies behind first.
    var bodies: [Body] {
        // Only a year of hours has bars, and there nothing is left of the days.
        let bars = scale.melting * (1 - scale.share.part(of: Design.Column.barsGo))
        let days = 1 - scale.melting * (1 - scale.share)
        return (days > 0 ? [Body(dayMarks(), seen: days * seen)] : [])
            + (bars > 0 ? [Body(barMarks(), seen: bars * seen)] : [])
    }

    /// Returns a block in the form of days on site or at home, in a tone that is more or less full.
    func block(_ box: Box, _ corners: Corners, isFilled: Bool, near: Double) -> Mark {
        let outline = scale.grown(Design.Column.outline, over: Design.Column.outlineGrows)
        let block = Mark.Block(box: box, corners: corners, outline: isFilled ? nil : outline)
        return Mark(form: .block(block), tone: isFilled ? .siteAway : .homeAway, opacity: 1)
            .turned(to: isFilled ? .site : .home, near)
    }
}
