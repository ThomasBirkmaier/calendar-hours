import HoursCore
import Testing

@testable import HoursScreen

/// The days of the week in a window in which they always stand.
struct StandingDaysTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    init() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
    }

    @Test(arguments: [400, 760, 1_120, 2_000.0])
    func `a row begins and ends beside the leaf of the week`(width: Double) {
        let room = Room.window(width)
        let leaf = room.columns(.resting(in: room.arrangement))
        let rows = scenario.window(room, room.arrangement.isWide ? nil : .hours(.week)).rows
        #expect(rows.count == 5)
        for row in rows {
            #expect(abs(row.box.left - leaf.left + 12) < 1e-9)
            #expect(abs(row.box.right - leaf.right - 12) < 1e-9)
            #expect(row.weekday.spot.left == leaf.left && row.hours.spot.left == leaf.right)
        }
    }
}
