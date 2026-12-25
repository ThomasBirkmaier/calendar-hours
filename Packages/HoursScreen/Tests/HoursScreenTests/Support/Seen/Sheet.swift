@testable import HoursScreen

/// A sheet of squares, on which one thing lies on the other.
struct Sheet {
    /// The side of the squares that count together, in points, because an edge moves by less than
    /// one.
    private static let area = 4.0

    /// The side of a square in points.
    private let square: Double
    private let left: Int
    private let top: Int
    /// How bright each square is, from 0 for black to 1 for the ground, from the top to the foot.
    private var rows: [[Double]]

    /// Creates an empty sheet for a part of the screen.
    init(_ space: Box, square: Double) {
        self.square = square
        let scaled = Shape(space).scaled(by: 1 / square).box
        let columns = Shape.squares(from: scaled.left, to: scaled.right)
        let numbers = Shape.squares(from: scaled.top, to: scaled.bottom)
        (left, top) = (columns.lowerBound, numbers.lowerBound)
        rows = Array(repeating: Array(repeating: 1, count: columns.count), count: numbers.count)
    }

    /// Returns how much the two places of both sheets are apart that differ most.
    func distance(to other: Self) -> Double {
        let side = Int(Self.area / square)
        var most = 0.0
        for start in stride(from: 0, to: rows.count, by: side) {
            var sums: [Int: Double] = [:]
            for row in start..<min(start + side, rows.count) {
                // The build of the tests goes over numbers ten times as fast as over pairs.
                let (own, others) = (rows[row], other.rows[row])
                for column in own.indices where own[column] != others[column] {
                    sums[column / side, default: 0] += own[column] - others[column]
                }
            }
            most = sums.values.reduce(most) { max($0, abs($1)) }
        }
        return most / Double(side * side)
    }

    /// Lays a shape on everything that is there.
    ///
    /// - Parameters:
    ///   - shape: Its space.
    ///   - hole: What it leaves free inside.
    ///   - grey: How bright it is.
    ///   - part: How much of it is seen, from 0 to 1.
    mutating func lay(_ shape: Shape, less hole: Shape?, _ grey: Double, _ part: Double) {
        guard part > 0, let width = rows.first?.count else { return }
        let whole = shape.scaled(by: 1 / square)
        let inside = hole?.scaled(by: 1 / square)
        for number in whole.rows.clamped(to: top..<top + rows.count) {
            let (own, free) = (whole.row(number), inside?.row(number))
            var row = rows[number - top]
            for column in own.squares.clamped(to: left..<left + width) {
                let cover = own.cover(of: column) - (free?.cover(of: column) ?? 0)
                let old = row[column - left]
                row[column - left] = old + (grey - old) * cover * part
            }
            rows[number - top] = row
        }
    }
}
