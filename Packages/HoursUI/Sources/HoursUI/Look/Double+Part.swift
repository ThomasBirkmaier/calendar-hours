extension Double {
    private static let pair = 2.0

    /// The number divided by two.
    var half: Self { self / Self.pair }

    /// Returns the number that lies a part of the way from this one to another one.
    func mixed(with other: Self, _ part: Self) -> Self {
        self + (other - self) * part
    }

    /// Returns which part of the way between two bounds this number has gone, from 0 to 1.
    func part(of bounds: ClosedRange<Self>) -> Self {
        let way = bounds.upperBound - bounds.lowerBound
        return min(max((self - bounds.lowerBound) / way, 0), 1)
    }

    /// Returns how much is left of something that goes while this number goes from one bound to
    /// the other, from 1 to 0.
    func rest(of bounds: ClosedRange<Self>) -> Self {
        1 - part(of: bounds)
    }
}
