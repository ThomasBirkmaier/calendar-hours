/// A line through values that stand one step apart, each lower than the one before.
///
/// Beyond its ends the line goes straight on.
struct Steps: Hashable {
    private let values: [Double]

    /// Creates the line through at least two values.
    init(_ values: [Double]) {
        self.values = values
    }

    /// Returns the value at a place, where 0 is the first value and 1 the second one.
    func value(at place: Double) -> Double {
        let index = min(max(Int(place), 0), values.dropFirst().count - 1)
        return values[index].mixed(with: values[index + 1], place - Double(index))
    }

    /// Returns the place of a value.
    func place(of value: Double) -> Double {
        let index = values.dropFirst().dropLast().count { $0 > value }
        let way = values[index + 1] - values[index]
        return Double(index) + (value - values[index]) / way
    }
}
