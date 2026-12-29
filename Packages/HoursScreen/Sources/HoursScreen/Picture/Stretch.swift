/// The first and the last of some weeks or days that belong together, by their numbers.
///
/// They are no whole numbers on the way from one period to another.
struct Stretch: Hashable {
    let first: Double
    let last: Double

    /// The place between both.
    var middle: Double { (first + last).half }
    /// How many weeks or days it has.
    var length: Double { last - first + 1 }

    /// Returns the stretch on the way to another one.
    func mixed(with other: Self, _ part: Double) -> Self {
        Self(
            first: first.mixed(with: other.first, part),
            last: last.mixed(with: other.last, part),
        )
    }

    /// Returns how far a week or a day belongs to it, from 0 to 1.
    func share(of number: Double) -> Double {
        (min(number - first, last - number) + 1).clamped(to: 0...1)
    }
}

extension Stretch {
    /// Creates the stretch of some weeks or days.
    init(_ numbers: ClosedRange<Int>) {
        self.init(first: Double(numbers.lowerBound), last: Double(numbers.upperBound))
    }
}
