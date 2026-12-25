/// A line through values at places, both in the order in which the places grow and the values fall.
///
/// Beyond its ends the line goes straight on.
struct Steps: Hashable {
    /// A value and where it lies.
    struct Point: Hashable {
        let place: Double
        let value: Double
    }

    private let points: [Point]

    /// Creates the line through at least two values.
    init(_ points: [Point]) {
        self.points = points
    }

    /// Returns the value at a place.
    func value(at place: Double) -> Double {
        let (start, end) = ends { $0.place < place }
        return start.value.mixed(
            with: end.value,
            (place - start.place) / (end.place - start.place),
        )
    }

    /// Returns the place of a value, or the first one where the line is level.
    func place(of value: Double) -> Double {
        let (start, end) = ends { $0.value > value }
        guard start.value != end.value else { return start.place }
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
