/// Where a figure goes to in a number of steps.
///
/// A tap takes one step. While a button is held, the figure runs on, and after the first steps it
/// goes from one round value to the next. So every value can be reached and none is far away.
enum HeldSteps {
    private static let fineSteps = 10

    /// Finds the value that a number of steps leads to.
    ///
    /// - Parameters:
    ///   - start: The value from which the figure runs on.
    ///   - count: The number of steps, negative for less.
    ///   - round: The value whose multiples the later steps go to.
    ///   - range: The values that are allowed.
    /// - Returns: The value, which never lies beyond the range.
    static func value(
        from start: Int,
        by count: Int,
        round: Int,
        in range: ClosedRange<Int>,
    ) -> Int {
        let first = min(max(count, -fineSteps), fineSteps)
        let near = start + first
        let others = count - first
        let multiple = (Double(near) / Double(round)).rounded(others < 0 ? .up : .down)
        let value = others == 0 ? near : (Int(multiple) + others) * round
        return min(max(value, range.lowerBound), range.upperBound)
    }
}
