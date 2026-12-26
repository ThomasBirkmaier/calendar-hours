import HoursCore
import Testing

@testable import HoursScreen

/// The dot and the reason of a day off on the way to an arrangement in which they stand on the
/// other side of its event.
struct DayOffWayTests {
    /// Returns what draws a week in a window, on one of whose days an event stands for a day off.
    private func drawings(
        _ reason: String,
        _ width: Double,
        on day: Day = Day(12, 10, 2_026),
    ) -> (Pose) -> WeekDrawing {
        var scenario = Scenario()
        scenario.addAllDay(reason, on: day...day)
        scenario.add("Review", on: day, at(12)..<at(18))
        return scenario.drawings(in: .window(width))
    }

    /// The dots of a drawing, each with how much is seen of it.
    private func dots(_ drawing: WeekDrawing) -> [(left: Double, seen: Double)] {
        drawing.marks.compactMap { mark in mark.dot.map { ($0.left, mark.opacity) } }
    }

    @Test
    func `from an open week to a page they go from before the event to behind it`() {
        let draw = drawings("Hiking", 700)
        let way = (0...50).map { draw(.resting(.hours(.week)).with(.page, Double($0) / 50)) }
        #expect(crossings(way, "Hiking").isEmpty)
        #expect([way[0], way[50]].map(isBefore) == [true, false])
    }

    @Test
    func `from a sheet to a page they go from before the event to behind it`() {
        let draw = drawings("Corpus Christi", 1_120)
        let way = (0...50).map { draw(.resting(in: .page).with(.sheet, 1 - Double($0) / 50)) }
        #expect(crossings(way, "Corpus Christi").isEmpty)
        #expect([way[0], way[50]].map(isBefore) == [true, false])
    }

    /// Returns the steps of a way at which the dot or the reason lies in the block of the event.
    private func crossings(_ way: [WeekDrawing], _ reason: String) -> [Int] {
        way.indices.filter { step in
            let block = way[step].blocks[0]
            // The scale of the times changes, so the block may reach a reason that is almost gone.
            let reasons = way[step].labels
                .filter { $0.text == reason && $0.mark.opacity > 0.4 }
                .compactMap(\.mark.label?.room)
                .map { $0.left...$0.right }
            let spans = reasons + dots(way[step]).map { ($0.left - 2)...($0.left + 2) }
            return spans.contains { $0.upperBound > block.left && $0.lowerBound < block.right }
        }
    }

    /// Returns whether the dot stands before the event.
    private func isBefore(_ drawing: WeekDrawing) -> Bool {
        dots(drawing)[0].left < drawing.blocks[0].left
    }

    @Test
    func `in the line of a closed week the dot stays`() {
        let draw = drawings("Hiking", 700)
        for step in 0...50 {
            let dots = dots(draw(Pose.resting().with(.page, Double(step) / 50)))
            #expect(dots.reduce(0) { $0 + $1.seen } > 0.99, "\(step)")
        }
    }

    /// The Friday spreads first, while the dot is still seen on both sides of the event.
    @Test
    func `the reason goes right behind the dot of its side`() {
        let draw = drawings("Hiking", 700, on: Day(16, 10, 2_026))
        var counts: Set<Int> = []
        for step in 0...50 {
            let drawing = draw(Pose.resting().with(.page, Double(step) / 50))
            let dots = dots(drawing)
            for reason in drawing.labels where reason.text == "Hiking" {
                // On its way in from the end of the times it waits until the dot has passed it.
                let left = (reason.mark.label?.room.left ?? 0) + Design.DayTime.nameAir
                #expect(dots.contains { 3.5...12.01 ~= left - $0.left }, "\(step)")
                counts.insert(dots.count)
            }
        }
        #expect(counts == [1, 2])
    }
}
