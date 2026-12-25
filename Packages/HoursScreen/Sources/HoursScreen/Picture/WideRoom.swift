import HoursCore

/// Everything as it stands at rest in one of the two arrangements in which the days of the week
/// always stand.
struct WideRoom {
    let heights: Heights
    /// The figure of the week with its days.
    let days: WideWeek
    /// Where week, month and year stand from left to right.
    let week: Leaf
    let month: Leaf
    let year: Leaf
    /// The place of the index line, on which the cursor of the strip stands.
    let index: Double

    /// Returns the line of the columns in a window with a height, on a whole point.
    static func base(in height: Double) -> Double { (height - Design.Standing.foot).rounded() }

    /// Returns the leaf on which a period of a length stands.
    func leaf(of unit: Period.Unit) -> Leaf {
        switch unit {
        case .week: week
        case .month: month
        case .year: year
        }
    }
}
