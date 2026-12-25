@testable import HoursScreen

extension Seen {
    private typealias Look = (place: Double, drawing: WeekDrawing)

    /// Returns a place on a way at which something jumps, or nil when all goes evenly.
    ///
    /// Where a mark is new or has gone far, it looks closer until both drawings are as good as at
    /// the same moment, and only then how much is seen of it.
    static func jump(
        from start: Double,
        to end: Double,
        _ drawing: (Double) -> WeekDrawing,
    ) -> Double? {
        let looks = stride(from: start, through: end, by: 1 / 24).map { Look($0, drawing($0)) }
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
        guard !start.drawing.isNear(end.drawing) else { return nil }
        guard abs(end.place - start.place) > 1e-5 else {
            return distance(start.drawing, end.drawing) > 0.15 ? start.place : nil
        }
        let place = (start.place + end.place) / 2
        let middle = Look(place, drawing(place))
        return jump(from: start, to: middle, drawing) ?? jump(from: middle, to: end, drawing)
    }
}
