import HoursCore
import Testing

@testable import HoursScreen

/// The sheet with the events of a day of the opened week.
struct RoomDaySheetTests {
    private static let rooms = [
        Room(size: Size(width: 375, height: 647)), Room(size: Size(width: 390, height: 640)),
        Room(size: Size(width: 402, height: 778)), Room(size: Size(width: 440, height: 860)),
        Room(size: Size(width: 440, height: 860), text: 1.4),
        Room(size: Size(width: 402, height: 778), text: 0.9),
        Room(size: Size(width: 900, height: 1_600)),
    ]

    private let monday = Day(12, 10, 2_026)

    /// Returns the rows of a week that is open, with an event on so many days.
    private func rows(of days: Int, in room: Room) -> [DayPlace] {
        var scenario = Scenario()
        for weekday in 0..<days {
            scenario.add("Focus", on: monday.advanced(by: weekday), at(9)..<at(12))
        }
        let pose = Pose.resting(.hours(.week))
        return scenario.weekPicture().drawing(pose, in: room, nil, width: Ruler.width(of:_:)).rows
    }

    @Test(arguments: rooms, 5...7)
    func `the events stand on one sheet with the row of their day`(room: Room, days: Int) {
        let rows = rows(of: days, in: room)
        #expect(rows.count == days)
        for (index, row) in rows.enumerated() {
            let sheet = room.sheet(around: row.box, lines: [1, 2], onSite: 1)
            let events = (21 + 21 + 16) * room.text
            #expect(abs(sheet.events.height - events) < 1e-6)
            #expect(abs(sheet.frame.height - row.box.height - events - 6 * room.text) < 1e-6)
            #expect(sheet.frame.left == 8 && sheet.frame.right == room.size.width - 8)
            // The titles begin where the times of day do, also with larger text.
            let titles = 20 + 68 * room.text
            #expect(abs(sheet.events.left - titles) < 1e-6)
            #expect(abs(sheet.events.right - room.size.width + 20) < 1e-6)
            #expect(sheet.event == 21 * room.text && sheet.line == 16 * room.text)
            if index < days / 2 {
                #expect(sheet.frame.top == row.box.top && sheet.events.top == row.box.bottom)
            } else {
                #expect(abs(sheet.frame.bottom - row.box.bottom) < 1e-6)
                #expect(abs(sheet.events.bottom - row.box.top) < 1e-6)
            }
        }
    }

    @Test(arguments: rooms, 5...7)
    func `however many events there are, the figures and the month stay free`(
        room: Room,
        days: Int,
    ) {
        for (index, row) in rows(of: days, in: room).enumerated() {
            let sheet = room.sheet(
                around: row.box,
                lines: Array(repeating: 1, count: 40),
                onSite: 1,
            )
            let isBelow = index < days / 2
            let end = isBelow ? sheet.frame.bottom : sheet.frame.top
            let open = room.open(onSite: 1)
            // The time with the commute has the 16 above the edge.
            let edge = isBelow ? open.month.top - 5 : open.figure + 36 * room.text
            #expect(abs(end - edge) < 1e-6)
            // The last line that is seen is a whole one, and it stands in the sheet.
            let lines = (sheet.events.height / room.text - 21 / 2 - 13 * 0.355) / 21
            #expect(abs(lines - lines.rounded()) < 1e-6)
            #expect(sheet.events.top >= sheet.frame.top)
            #expect(sheet.events.bottom <= sheet.frame.bottom - (isBelow ? 6 * room.text : 0))
        }
    }

    @Test(arguments: rooms.filter { $0.text <= 1 })
    func `an ordinary day has room for the way to work and back and three events`(
        room: Room
    ) {
        let sheets = rows(of: 5, in: room)
            .map { room.sheet(around: $0.box, lines: [1, 1, 1, 1, 1], onSite: 1) }
        #expect(sheets.allSatisfy { abs($0.events.height - 5 * 21 * room.text) < 1e-6 })
    }
}
