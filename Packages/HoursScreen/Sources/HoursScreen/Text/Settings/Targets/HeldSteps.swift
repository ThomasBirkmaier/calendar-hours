/// Where a figure goes to in a number of steps.
///
/// A tap takes one step. While a button is held, the figure runs on, and after the first steps it
/// goes from one multiple of five to the next. So every value can be reached and none is far away.
enum HeldSteps {
    private static let fineSteps = 5
    private static let coarseStep = 5

    /// Returns the value that a number of steps leads to, down for a negative number, but not
    /// beyond a range.
    static func value(from start: Int, by count: Int, in range: ClosedRange<Int>) -> Int {
        let first = min(max(count, -fineSteps), fineSteps)
        let near = start + first
        let others = count - first
        let multiple = (Double(near) / Double(coarseStep)).rounded(others < 0 ? .up : .down)
        let value = others == 0 ? near : (Int(multiple) + others) * coarseStep
        return min(max(value, range.lowerBound), range.upperBound)
    }
}
