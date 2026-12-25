@testable import HoursScreen

extension Seen {
    private typealias Look = (place: Double, drawing: WeekDrawing.Look)

    /// Returns a place on a way at which something jumps, or nil when all goes evenly.
    ///
    /// Where a mark is new or does not go evenly, it looks closer until both drawings look alike or
    /// are as good as at the same moment.
    static func jump(
        from start: Double,
        to end: Double,
        _ drawing: (Double) -> WeekDrawing,
    ) -> Double? {
        let looks = stride(from: start, through: end, by: 1 / 24)
            .map { Look($0, WeekDrawing.Look(drawing($0))) }
        for (look, next) in zip(looks, looks.dropFirst()) {
            if let place = jump(from: look, to: next, drawing) { return place }
        }
        return nil
    }

    private static func jump(
        from start: Look,
        to end: Look,
        _ drawing: (Double) -> WeekDrawing,
    ) -> Double? {
        let way = end.place - start.place
        if start.drawing.isNear(end.drawing) || way < 1e-3 && isAlike(start, end, square: 4) {
            return nil
        }
        guard way > 1e-5 else { return isAlike(start, end, square: 1) ? nil : start.place }
        let place = (start.place + end.place) / 2
        let middle = Look(place, WeekDrawing.Look(drawing(place)))
        guard !middle.drawing.isMidway(from: start.drawing, to: end.drawing) else { return nil }
        return jump(from: start, to: middle, drawing) ?? jump(from: middle, to: end, drawing)
    }

    /// Returns whether nobody sees a difference between two drawings.
    private static func isAlike(_ start: Look, _ end: Look, square: Double) -> Bool {
        distance(start.drawing, end.drawing, square: square) <= 0.15
    }
}
