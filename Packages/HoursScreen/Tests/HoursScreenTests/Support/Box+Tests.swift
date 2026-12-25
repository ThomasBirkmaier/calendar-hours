@testable import HoursScreen

extension Box {
    static let zero = Self(left: 0, top: 0, width: 0, height: 0)

    /// The height of its middle.
    var level: Double { top + height / 2 }

    /// Returns the least box around some places, or an empty one without any.
    static func around(_ spots: [Spot]) -> Self {
        let (lefts, tops) = (spots.map(\.left), spots.map(\.top))
        let (left, top) = (lefts.min() ?? 0, tops.min() ?? 0)
        return Self(
            left: left,
            top: top,
            width: (lefts.max() ?? 0) - left,
            height: (tops.max() ?? 0) - top,
        )
    }

    /// Returns how far this box reaches into another one, by the shorter way out; not more than 0
    /// when they share nothing.
    func overlap(with other: Self) -> Double {
        min(
            min(right, other.right) - max(left, other.left),
            min(bottom, other.bottom) - max(top, other.top),
        )
    }
}
