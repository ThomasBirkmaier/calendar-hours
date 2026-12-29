import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The rows above the strip, each of which goes on by its own length under a finger.
struct RowSwipeTests {
    private static let units: [Period.Unit] = [.week, .month, .year]

    /// Returns a screen that frames a period.
    private func screen(_ unit: Period.Unit) -> Screen {
        var screen = Screen.on()
        if unit != .week { screen.take(.tap(.hours(unit)), at: start - 9) }
        return screen
    }

    /// Returns a point in the middle of the row of a period.
    private func spot(_ row: Period.Unit, on screen: Screen) -> Spot {
        let heights = screen.room.heights(screen.pose(at: start))
        let top =
            switch row {
            case .week: heights.month.top.half
            case .month: (heights.month.top + heights.month.bottom).half
            case .year: (heights.year.top + heights.year.bottom).half
            }
        return Spot(left: 300, top: top)
    }

    @Test(arguments: units, units)
    func `a finger goes on by the period of its row, whatever the strip frames`(
        row: Period.Unit,
        frame: Period.Unit,
    ) {
        for (way, step) in [(-90.0, 1), (90, -1)] {
            var screen = screen(frame)
            let first = screen.place.period(row)
            screen.drag(.begins(.across, from: spot(row, on: screen)), at: start)
            screen.drag(.moves(way), at: start + 0.1)
            screen.drag(.ends(speed: way * 5), at: start + 0.1)
            #expect(screen.place.period(row) == first.advanced(by: step))
            #expect(screen.place.unit == frame && screen.rests(soonAfter: start + 0.1))
        }
    }

    @Test(arguments: [Period.Unit.week, .month])
    func `a year stands still while a finger goes over the weeks or the months`(row: Period.Unit) {
        var screen = screen(.year)
        let before = screen.pose(at: start)
        screen.drag(.begins(.across, from: spot(row, on: screen)), at: start)
        screen.drag(.moves(-120), at: start)
        #expect(screen.pose(at: start).withoutFigures == before.withoutFigures)
        screen.drag(.ends(speed: -900), at: start)
        // Only the glass goes to the week that is read then.
        let years = stride(from: 0, through: 1, by: frame)
            .map { screen.pose(at: start + $0).yearPlace }
        #expect(years.allSatisfy(\.isWhole) && screen.pose(at: start + 1).week > before.week)
    }

    @Test(arguments: units)
    func `below the rows and without a place the finger goes on by what the strip frames`(
        frame: Period.Unit
    ) {
        let screen = screen(frame)
        let end = screen.room.heights(screen.pose(at: start)).year.bottom
        #expect(screen.unit(at: Spot(left: 9, top: end + 1), start) == frame)
        #expect(screen.unit(at: nil, start) == frame)
    }

    @Test
    func `only the beginning says where the finger came down`() {
        let spot = Spot(left: 300, top: 200)
        #expect(Drag.begins(.across, from: spot).start == spot)
        #expect([Drag.moves(9), .ends(speed: 9), .lost].allSatisfy { $0.start == nil })
    }

    @Test
    func `on the events of a day the finger goes on by weeks`() {
        var screen = Screen.on()
        screen.take(.day(Day(12, 10, 2_026)), at: start - 9)
        #expect(screen.unit(at: spot(.year, on: screen), start) == .week)
    }

    @Test
    func `a finger that pulls the year along brings the next one under it`() {
        var screen = screen(.year)
        let week = Weeks.number(of: Day(13, 8, 2_026))
        let place = screen.scale(at: start).middle(of: week)
        screen.drag(.begins(.across, from: spot(.year, on: screen)), at: start)
        for way in stride(from: 0.0, through: -380, by: -20) {
            screen.drag(.moves(way), at: start)
            #expect(abs(screen.scale(at: start).middle(of: week) - (place + way)) < 0.01)
        }
        screen.drag(.ends(speed: 0), at: start)
        #expect(screen.period(.year, at: start) == Period(.year, containing: Day(1, 7, 2_027)))
    }
}
