import Foundation

@testable import HoursScreen

/// A box with round corners on a sheet of squares with a side of 1.
struct Shape {
    /// A row of it: where it begins and ends, and how much of the row it is high.
    struct Row {
        let start: Double
        let end: Double
        let part: Double

        /// The squares of the row that it touches.
        var squares: Range<Int> { Shape.squares(from: start, to: end) }

        /// Returns how much of a square it covers.
        func cover(of square: Int) -> Double {
            Shape.shared(Double(square), start, end) * part
        }
    }

    let box: Box
    /// The radius of its corners on the left and on the right.
    let left: Double
    let right: Double

    /// The rows that it touches.
    var rows: Range<Int> { Self.squares(from: box.top, to: box.bottom) }

    /// Returns the squares that a way touches.
    static func squares(from start: Double, to end: Double) -> Range<Int> {
        let first = Int(start.rounded(.down))
        return first..<max(Int(end.rounded(.up)), first)
    }

    /// Returns how much of a square lies between two places.
    private static func shared(_ square: Double, _ start: Double, _ end: Double) -> Double {
        max(min(end, square + 1) - max(start, square), 0)
    }

    /// Returns how far a corner takes something away at some depth below the edge.
    private static func inset(_ radius: Double, at depth: Double) -> Double {
        let rest = max(radius - depth, 0)
        return radius - (radius * radius - rest * rest).squareRoot()
    }

    /// Returns a row, as wide as it is in the middle of this row.
    func row(_ number: Int) -> Row {
        let top = Double(number)
        let depth = max(min(top + 0.5 - box.top, box.bottom - top - 0.5), 0)
        return Row(
            start: box.left + Self.inset(left, at: depth),
            end: box.right - Self.inset(right, at: depth),
            part: Self.shared(top, box.top, box.bottom),
        )
    }

    /// Returns the shape in another measure.
    func scaled(by factor: Double) -> Self {
        Self(
            box: Box(
                left: box.left * factor,
                top: box.top * factor,
                width: box.width * factor,
                height: box.height * factor,
            ),
            left: left * factor,
            right: right * factor,
        )
    }

    /// Returns the shape without an edge of some width.
    func inside(_ edge: Double) -> Self {
        Self(
            box: box.grown(by: -edge, atEnds: -edge),
            left: max(left - edge, 0),
            right: max(right - edge, 0),
        )
    }
}

extension Shape {
    /// Creates the shape with the same corners everywhere.
    init(_ box: Box, radius: Double = 0) { self.init(box: box, left: radius, right: radius) }

    /// Creates the shape that an outline of straight pieces goes around.
    init(_ outline: Mark.Outline, in box: Box) {
        let upper = outline.points.filter { $0.top - box.top < 1e-6 }.map(\.left)
        self.init(
            box: box,
            left: (upper.min() ?? box.left) - box.left,
            right: box.right - (upper.max() ?? box.right),
        )
    }
}
