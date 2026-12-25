extension Double {
    /// A whole turn, as an angle.
    static let turn = pi + pi
    private static let pair = 2.0
    private static let smoothness = (square: 3.0, cube: 2.0)

    /// The number divided by two.
    var half: Self { self / Self.pair }

    /// This part of a way for something that sets out and arrives gently.
    var eased: Self {
        self * self * (Self.smoothness.square - Self.smoothness.cube * self)
    }

    /// How much is seen of two things on this way from one to the other, when each has gone before
    /// the other one comes: nothing in the middle and all at both ends.
    var turning: Self { abs(self + self - 1) }

    /// Returns the number that lies a part of the way from this one to another one.
    func mixed(with other: Self, _ part: Self) -> Self {
        self + (other - self) * part
    }

    /// Returns the number itself, or the nearer bound when it lies outside of both.
    func clamped(to bounds: ClosedRange<Self>) -> Self {
        min(max(self, bounds.lowerBound), bounds.upperBound)
    }

    /// Returns which part of the way between two bounds this number has gone, from 0 to 1.
    func part(of bounds: ClosedRange<Self>) -> Self {
        let way = bounds.upperBound - bounds.lowerBound
        return ((self - bounds.lowerBound) / way).clamped(to: 0...1)
    }

    /// Returns this part of a whole as a part of a rest of it, at most all of the rest.
    func part(ofRest rest: Self) -> Self { self < rest ? self / rest : 1 }
}
