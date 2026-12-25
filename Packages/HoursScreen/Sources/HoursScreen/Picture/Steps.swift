/// A line through values at places, both in the order in which the places grow and the values fall.
///
/// Beyond its ends the line goes straight on. Two points at its beginning that are the same say
/// that it is level before them.
struct Steps: Hashable {
    /// A value and where it lies.
    struct Point: Hashable {
        let place: Double
        let value: Double
    }

    /// More than what a value can have lost in its last digits.
    static let noise = 1e-9

    private let points: [Point]

    /// Creates the line through at least two values.
    init(_ points: [Point]) {
        self.points = points
    }

    /// Returns the value at a place.
    func value(at place: Double) -> Double {
        let (start, end) = ends { $0.place <= place }
        guard start.place != end.place else { return start.value }
        return start.value.mixed(
            with: end.value,
            (place - start.place) / (end.place - start.place),
        )
    }

    /// Returns the place of a value, or the last one where the line is level.
    func place(of value: Double) -> Double {
        let (start, end) = ends { $0.value >= value - Self.noise }
        guard start.value != end.value else { return end.place }
        return start.place.mixed(
            with: end.place,
            (value - start.value) / (end.value - start.value),
        )
    }

    /// Returns the two points around what lies behind some of the points.
    private func ends(behind isPassed: (Point) -> Bool) -> (Point, Point) {
        let index = points.dropFirst().dropLast().count(where: isPassed)
        return (points[index], points[index + 1])
    }
}
