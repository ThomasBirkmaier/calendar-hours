import HoursScreen

extension EventGrid {
    /// Returns the height of a row with so many lines.
    func height(ofRow lines: Int) -> Double { row + Double(lines - 1) * line }

    /// Returns the height of rows with so many lines each.
    func height(of counts: [Int]) -> Double { counts.reduce(0) { $0 + height(ofRow: $1) } }

    /// Returns how far below the top of a row the foot of its first line lies.
    func foot(text: Double) -> Double { row.half + OnMiddle.foot * text }
}
