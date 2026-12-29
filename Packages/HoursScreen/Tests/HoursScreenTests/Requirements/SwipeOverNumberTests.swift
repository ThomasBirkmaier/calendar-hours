import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The person swipes over the hours of a week, a month or a year.
struct SwipeOverNumberTests {
    /// Returns the days of the period of a row before and after a finger has gone over it.
    private func days(
        over row: Period.Unit,
        by way: Double,
        opened: Period.Unit,
    ) -> [ClosedRange<Day>] {
        var screen = Screen.on(Day(13, 1, 2_027))
        if opened != .week { screen.take(.tap(.hours(opened)), at: start - 9) }
        let before = screen.place.period(row)
        let heights = screen.room.heights(screen.pose(at: start))
        let top =
            switch row {
            case .week: heights.month.top - 1
            case .month: heights.month.top + 1
            case .year: heights.year.top + 1
            }
        screen.drag(.begins(.across, from: Spot(left: 200, top: top)), at: start)
        screen.drag(.moves(way), at: start + 0.1)
        screen.drag(.ends(speed: way * 5), at: start + 0.1)
        return [before.days, screen.period(row, at: screen.restsFrom(at: start + 0.1)).days]
    }

    @Test
    func `[SR-35414e71f43d/AK-tkrv] a week goes on by a week while the year is open`() {
        let weeks = days(over: .week, by: -90, opened: .year)
        #expect(weeks[0] == Day(11, 1, 2_027)...Day(17, 1, 2_027))
        #expect(weeks[1] == Day(18, 1, 2_027)...Day(24, 1, 2_027))
    }

    @Test
    func `[SR-35414e71f43d/AK-p978] a month goes on by a month while the year is open`() {
        let months = days(over: .month, by: -90, opened: .year)
        #expect(months[1] == Day(1, 2, 2_027)...Day(28, 2, 2_027))
    }

    @Test
    func `[SR-35414e71f43d/AK-bnfq] a year goes back by a year while no number is open`() {
        let years = days(over: .year, by: 90, opened: .week)
        #expect(years[1] == Day(1, 1, 2_026)...Day(31, 12, 2_026))
    }
}
