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

    @Test(arguments: rooms, 5...7)
    func `the events stand on one sheet with the row of their day`(room: Room, days: Int) {
        let opening = room.opening(.rows(days))
        for index in 0..<days {
            let sheet = room.sheet(ofDay: index, of: days, lines: [1, 2])
            let (top, bottom) = (
                opening.middle(of: index) - opening.row / 2,
                opening.middle(of: index) + opening.row / 2,
            )
            let events = (21 + 21 + 16) * room.text
            #expect(abs(sheet.events.height - events) < 1e-6)
            #expect(abs(sheet.frame.height - opening.row - events - 6 * room.text) < 1e-6)
            #expect(sheet.frame.left == 8 && sheet.frame.right == room.size.width - 8)
            #expect(sheet.events.left == 88 && sheet.events.right == room.size.width - 20)
            #expect(sheet.event == 21 * room.text && sheet.line == 16 * room.text)
            if index < days / 2 {
                #expect(abs(sheet.frame.top - top) < 1e-6 && abs(sheet.events.top - bottom) < 1e-6)
            } else {
                #expect(abs(sheet.frame.bottom - bottom) < 1e-6)
                #expect(abs(sheet.events.bottom - top) < 1e-6)
            }
        }
    }

    @Test(arguments: rooms, 5...7)
    func `however many events there are, the figures and the month stay free`(
        room: Room,
        days: Int,
    ) {
        for index in 0..<days {
            let sheet = room.sheet(ofDay: index, of: days, lines: Array(repeating: 1, count: 40))
            let isBelow = index < days / 2
            let end = isBelow ? sheet.frame.bottom : sheet.frame.top
            let edge = isBelow ? room.open.month - 5 : room.open.figure + 20 * room.text
            #expect(abs(end - edge) < 1e-6)
            // The last line that is seen is a whole one, and it stands in the sheet.
            let rows = (sheet.events.height / room.text - 15.2) / 21
            #expect(abs(rows - rows.rounded()) < 1e-6)
            #expect(sheet.events.top >= sheet.frame.top)
            #expect(sheet.events.bottom <= sheet.frame.bottom - (isBelow ? 6 * room.text : 0))
        }
    }

    @Test(arguments: rooms.filter { $0.text <= 1 })
    func `an ordinary day has room for the way to work and back and three events`(room: Room) {
        let sheets = (0..<5).map { room.sheet(ofDay: $0, of: 5, lines: [1, 1, 1, 1, 1]) }
        #expect(sheets.allSatisfy { abs($0.events.height - 5 * 21 * room.text) < 1e-6 })
    }
}
