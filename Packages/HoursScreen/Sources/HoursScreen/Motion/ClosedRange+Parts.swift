extension ClosedRange where Bound == Double {
    /// The way from one bound to the other.
    var length: Double { upperBound - lowerBound }
    /// The place between both bounds.
    var middle: Double { lowerBound + length.half }

    /// Returns the value that lies a part of the way between the bounds.
    func value(at part: Double) -> Double {
        lowerBound.mixed(with: upperBound, part)
    }

    /// Returns the range that lies a part of the way to another one.
    func mixed(with other: Self, _ part: Double) -> Self {
        let start = lowerBound.mixed(with: other.lowerBound, part)
        return start...Swift.max(start, upperBound.mixed(with: other.upperBound, part))
    }
}
