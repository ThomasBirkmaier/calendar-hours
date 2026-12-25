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

    /// Returns the hours that stand above the days, and the middle of each.
    private func times(in room: Room) -> [(String, Double)] {
        scenario.window(room).labels
            .filter { $0.text.hasSuffix(":00") }
            .map { ($0.text, $0.mark.label?.room.middle ?? 0) }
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

    @Test(arguments: [760, 1_120.0])
    mutating func `the times go from 7 to 21 also in a week without an event, or further for one`(
        width: Double
    ) {
        let room = Room.window(width)
        let leaf = room.columns(.resting(in: room.arrangement))
        let (start, end) = (leaf.left + 68, leaf.right - 58)
        let usual = times(in: room)
        #expect(usual.map(\.0) == ["08:00", "12:00", "16:00", "20:00"])
        #expect(abs(usual[0].1 - start - (end - start) / 14) < 0.001)
        scenario.events = []
        #expect(times(in: room).map(\.1) == usual.map(\.1))
        scenario.add("Night", on: monday, at(22)..<at(23, 30))
        #expect(abs(times(in: room)[0].1 - start - (end - start) / 17) < 0.001)
    }

    @Test(arguments: [760, 1_120.0])
    mutating func `a name beside its block has a ground of its own, and no line touches it`(
        width: Double
    ) throws {
        scenario.events = []
        scenario.add("Review", on: monday, at(11)..<at(11, 30))
        let drawing = scenario.window(.window(width))
        let block = try #require(drawing.blocks.first)
        let index = drawing.marks.firstIndex { $0.label?.texts == ["Review"] }
        let place = try #require(index)
        let (ground, name) = (drawing.marks[place - 1], drawing.marks[place])
        #expect(name.tone == .soft && name.opacity == 1 && name.label?.style.weight == .regular)
        #expect(ground.tone == .open && abs((ground.block?.left ?? 0) - block.right - 4) < 0.51)
        #expect(ground.block.map { $0.width > 6 * 7.8 && $0.height >= 17.5 } == true)
        #expect(abs((name.label?.room.level ?? 0) - (ground.block?.level ?? 1)) < 0.26)
        // The lines of the hours lie behind it.
        #expect(drawing.marks.lastIndex { $0.tone == .line }.map { $0 < place - 1 } == true)
    }
}
