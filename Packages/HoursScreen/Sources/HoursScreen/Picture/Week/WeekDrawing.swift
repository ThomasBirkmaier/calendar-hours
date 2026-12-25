/// Everything of the week above the strip at one moment.
public struct WeekDrawing: Hashable, Sendable {
    /// What is drawn, what lies behind first.
    ///
    /// It needs a drawing of its own, because open marks take away what lies behind them.
    public let marks: [Mark]
    /// The rows of the days, or nothing as long as the week is a line.
    public let rows: [DayPlace]
    /// Where the note stands, or nil without one or when it is not seen.
    public let note: NotePlace?
}
