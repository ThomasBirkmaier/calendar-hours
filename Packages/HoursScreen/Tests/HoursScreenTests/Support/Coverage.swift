import HoursCore

@testable import HoursScreen

/// How much of each small square of the screen is covered, apart for each kind of thing.
///
/// Two drawings that look alike have about the same coverage, whatever marks they are made of. So
/// it tells whether something jumps.
struct Coverage {
    /// The side of a square, which is also the least width of a line here.
    private static let side = 8.0
    /// How many squares there are at most below each other.
    private static let rows = 1_000

    /// For each kind of thing how much of each square is covered, by the number of the square.
    private var parts: [String: [Int: Double]] = [:]
    /// The space of the outline that was added last.
    private var outlined: Box?

    init(_ drawing: WeekDrawing) {
        for mark in drawing.marks { add(mark) }
        for row in drawing.rows {
            // The date does not count, because that of today is there at once.
            for text in [row.weekday, row.hours] {
                let place = Box(left: text.spot.left, top: text.spot.top, width: 0, height: 0)
                add(place.grown(by: 8, atEnds: 8), text.opacity, "text of \(row.id.weekday)")
            }
        }
        for text in drawing.note?.texts ?? [] {
            let box = Box(
                left: text.place.spot.left,
                top: text.place.spot.top,
                width: text.width,
                height: 8,
            )
            add(box, text.place.opacity, "note")
        }
    }

    /// Returns how much of each square between two places is covered in one direction.
    private static func parts(
        from start: Double,
        to end: Double,
    ) -> [(square: Int, part: Double)] {
        (Int((start / side).rounded(.down))...Int((end / side).rounded(.down)))
            .map { square in
                let left = Double(square) * side
                return (square, max(min(end, left + side) - max(start, left), 0) / side)
            }
    }

    /// Returns how much the most different squares of two drawings are apart, from 0 to 1.
    func distance(to other: Self) -> Double {
        var most = 0.0
        for kind in Set(parts.keys).union(other.parts.keys) {
            let (own, others) = (parts[kind] ?? [:], other.parts[kind] ?? [:])
            for (square, part) in own {
                most = max(most, abs(min(part, 1) - min(others[square] ?? 0, 1)))
            }
            for (square, part) in others where own[square] == nil {
                most = max(most, min(part, 1))
            }
        }
        return most
    }

    private mutating func add(_ mark: Mark) {
        // What takes something away belongs to what covers it.
        guard mark.tone != .open else { return }
        if let box = mark.space {
            // While a block is filled, its outline is still there.
            if mark.tone == .home || outlined != box { add(box, mark.opacity, "block") }
            if mark.tone == .site { add(box, mark.opacity, "filled block") }
            outlined = mark.tone == .home ? box : nil
        } else if let label = mark.label, let text = label.texts.first {
            let width = Ruler.width(of: text, label.style)
            let box = Box(
                left: label.room.middle - width / 2,
                top: label.room.top,
                width: width,
                height: label.room.height,
            )
            add(box, mark.opacity, "label in \(mark.tone)")
        } else if let dot = mark.dot, let radius = mark.radius {
            let box = Box(left: dot.left, top: dot.top, width: 0, height: 0)
            add(box.grown(by: radius, atEnds: radius), mark.opacity, "dot")
        } else if let start = mark.line.first, let end = mark.line.last {
            let box = Box(
                left: start.left,
                top: min(start.top, end.top),
                width: end.left - start.left,
                height: abs(end.top - start.top),
            )
            let isUpright = start.left == end.left
            let wide = Self.side / 2
            add(
                box.grown(by: isUpright ? wide : 0, atEnds: isUpright ? 0 : wide),
                mark.opacity,
                "line in \(mark.tone)",
            )
        }
    }

    private mutating func add(_ box: Box, _ opacity: Double, _ kind: String) {
        guard opacity > 0 else { return }
        for column in Self.parts(from: box.left, to: box.right) {
            for row in Self.parts(from: box.top, to: box.bottom) {
                let square = column.square * Self.rows + row.square
                parts[kind, default: [:]][square, default: 0] += column.part * row.part * opacity
            }
        }
    }
}

extension Coverage {
    /// Returns a place on a way at which something jumps, or nil when all goes evenly.
    ///
    /// Where two drawings differ much, it looks closer until they are as good as the same moment.
    static func jump(
        from start: Double,
        to end: Double,
        _ drawing: (Double) -> WeekDrawing,
    ) -> Double? {
        let places = stride(from: start, through: end, by: 1 / 24).map { ($0, Self(drawing($0))) }
        return zip(places, places.dropFirst()).lazy
            .compactMap { jump(from: $0, to: $1, drawing) }
            .first
    }

    private static func jump(
        from start: (place: Double, coverage: Self),
        to end: (place: Double, coverage: Self),
        _ drawing: (Double) -> WeekDrawing,
    ) -> Double? {
        guard start.coverage.distance(to: end.coverage) > 0.25 else { return nil }
        guard abs(end.place - start.place) > 1e-6 else { return start.place }
        let place = (start.place + end.place) / 2
        let middle = (place, Self(drawing(place)))
        return jump(from: start, to: middle, drawing) ?? jump(from: middle, to: end, drawing)
    }
}
