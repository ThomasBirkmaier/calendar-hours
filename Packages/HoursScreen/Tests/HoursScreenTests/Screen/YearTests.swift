import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The year that the strip shows, where one year ends and another one begins.
struct YearTests {
    /// Returns how far a touch or a step moves the cursor and the week under it at once, in points.
    private func leap(_ screen: inout Screen, at moment: Date, _ act: (inout Screen) -> Void)
        -> Double
    {
        let week = Weeks.number(of: screen.day(at: moment))
        let before = screen.scale(at: moment)
        act(&screen)
        let after = screen.scale(at: moment)
        return max(
            abs(after.cursor - before.cursor),
            abs(after.middle(of: week) - before.middle(of: week)),
        )
    }

    @Test(arguments: Array(stride(from: -21, through: 21, by: 7)), [-60.0, -20, 20, 60])
    func `two fingers that drift on their way to the year never move the picture`(
        days: Int,
        drift: Double,
    ) {
        var screen = Screen.on(Day(1, 1, 2_027).advanced(by: days))
        let year = screen.place.period(.year)
        screen.scroll(.touched(0), at: start)
        screen.pinch(.begins, at: start)
        let week = screen.pose(at: start).week
        for step in 1...60 {
            let part = Double(step) / 60
            let moment = start + part / 2
            screen.pinch(.moves(exp(-2 * part)), at: moment)
            let way = leap(&screen, at: moment) { $0.scroll(.moved(drift * part), at: moment) }
            #expect(way == 0 && screen.pose(at: moment).week == week)
            #expect(screen.tellsOfWeekUnderCursor(at: moment))
        }
        screen.scroll(.rested, at: start + 0.5)
        screen.pinch(.ends, at: start + 0.5)
        #expect(screen.place.period(.year) == year && screen.rests(soonAfter: start + 0.5))
    }

    @Test
    func `two fingers that scroll into another year before they zoom see that one`() {
        var screen = Screen.on(Day(30, 12, 2_026))
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(200), at: start)
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.1), at: start)
        let scale = screen.scale(at: start)
        let week = screen.pose(at: start).nearestWeek
        #expect(screen.period(.year, at: start).days.contains(Day(1, 7, 2_027)))
        #expect(scale.visibility(of: week) == 1 && (20...420).contains(scale.cursor))
    }

    @Test
    func `a trackpad leads the strip out of a year as soon as it has zoomed into it`() {
        var screen = Screen.on(Day(30, 12, 2_026))
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(-50), at: start)
        #expect(screen.day(at: start) == Day(30, 12, 2_026))
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(7), at: start)
        let way = leap(&screen, at: start) { $0.pinch(.ends, at: start) }
        #expect(way < 0.01)
        screen.scroll(.moved(70), at: start)
        #expect(screen.period(.year, at: start).days.contains(Day(1, 6, 2_027)))
        screen.scroll(.rested, at: start)
        #expect(screen.place.unit == .week && screen.rests(soonAfter: start))
    }

    @Test(arguments: [-1, 1])
    func `the next year comes from the side, and the figures turn on half of its way`(count: Int) {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start - 9)
        let year = screen.place.period(.year)
        screen.take(.move(count), at: start)
        let moments = stride(from: 0, through: 1, by: frame).map { start + $0 }
        let years = moments.map { screen.pose(at: $0).yearPlace.years }
        let ways = years.map { ($0 - 2_026) * Double(count) }
        #expect(ways.first == 0 && zip(ways, ways.dropFirst()).allSatisfy { $0 <= $1 })
        for (moment, way) in zip(moments, ways) where abs(way - 0.5) > 0.01 {
            let next = year.advanced(by: way > 0.5 ? count : 0)
            #expect(screen.period(.year, at: moment) == next)
        }
        // It is there as soon as the next week would be.
        #expect(ways[18] > 0.5 && ways[72] > 0.98 && screen.rests(soonAfter: start))
    }

    @Test(arguments: [0.02, 0.06, 0.1, 0.14, 0.2])
    func `a step into the next year right after the year was closed moves the cursor evenly`(
        after: Double
    ) {
        var screen = Screen.on(Day(30, 12, 2_026))
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.take(.back, at: start)
        let moment = start + after
        #expect(leap(&screen, at: moment) { $0.take(.move(1), at: moment) } < 0.01)
        #expect(screen.rests(soonAfter: moment))
        // The cursor goes to its place in the middle and not beyond it.
        let cursors = stride(from: moment, to: screen.restsFrom(at: moment), by: frame)
            .map { screen.scale(at: $0).cursor }
        #expect(cursors.allSatisfy { $0 > 215 && $0 < 420 })
    }

    @Test(arguments: [0.1, 0.15, 0.2, 0.3])
    func `another year glides in while the neighbours of the first one are still seen`(
        after: Double
    ) {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start)
        let moment = start + after
        #expect(leap(&screen, at: moment) { $0.take(.move(1), at: moment) } < 0.01)
        #expect(screen.rests(soonAfter: moment))
        let cursors = stride(from: moment, to: screen.restsFrom(at: moment), by: frame)
            .map { screen.scale(at: $0).cursor }
        #expect(cursors.allSatisfy((0...440).contains))
        // The next one joins in, although it now has the strip for itself.
        let next = start + 0.44
        #expect(screen.pose(at: next).year > 0.99)
        #expect(leap(&screen, at: next) { $0.take(.move(1), at: next) } < 0.01)
        #expect(screen.rests(soonAfter: next))
    }
}
