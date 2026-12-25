/// Where the times of day lie in the opened week, from its left to its right.
struct TimeScale: Hashable {
    /// The first and the last time in hours.
    let hours: ClosedRange<Double>
    /// Where both lie.
    let places: ClosedRange<Double>

    /// How wide an hour is.
    var hour: Double {
        (places.upperBound - places.lowerBound) / (hours.upperBound - hours.lowerBound)
    }

    /// Returns where a time lies, or the nearer end for one beyond the scale.
    func place(of time: Double) -> Double {
        (places.lowerBound + (time - hours.lowerBound) * hour).clamped(to: places)
    }

    /// Returns where an event lies.
    ///
    /// A short one keeps the least width, so that it stays seen.
    func places(of times: ClosedRange<Double>) -> ClosedRange<Double> {
        let least = Design.DayLine.least
        let start = min(place(of: times.lowerBound), places.upperBound - least)
        return start...max(place(of: times.upperBound), start + least)
    }
}
