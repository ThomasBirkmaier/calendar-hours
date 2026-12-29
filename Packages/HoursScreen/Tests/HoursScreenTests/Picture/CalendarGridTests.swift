import Testing

@testable import HoursScreen

/// The places of the other calendars on a sheet.
struct CalendarGridTests {
    @Test(arguments: [
        Size(width: 1_040, height: 600), Size(width: 1_120, height: 720),
        Size(width: 1_512, height: 944), Size(width: 2_560, height: 1_400),
    ])
    func `two columns with three rows go on where the last three days stand`(size: Size) {
        let room = Room.window(size)
        let pose = Pose.resting(in: .sheet)
        let (cells, place) = (room.calendarGrid(pose), room.others(pose))
        #expect(cells.count == 6)
        for (index, cell) in cells.enumerated() {
            #expect(cell.left == (index.isMultiple(of: 2) ? place.left : cells[1].left))
            #expect(cell.width == (place.width - 28) / 2)
            // The dots of a column stand below the name of the period or below one another.
            #expect(room.calendarDot(in: cell).left == cell.left)
            #expect(abs(room.calendarText(in: cell).left - cell.left - 16) < 1e-9)
        }
        #expect(abs(cells[1].left - cells[0].right - 28) < 1e-9)
        #expect(abs(cells[1].right - place.right) < 1e-9)
        let days = room.rows(of: 5, pose)
        for (cell, day) in zip([cells[0], cells[2], cells[4]], 2...4) {
            #expect(abs(cell.top - days.top - Double(day) * days.row) < 1e-6)
            #expect(abs(cell.height - days.row) < 1e-6)
        }
    }

    @Test
    func `the calendars stand in one line until nothing of them is seen on the way to a sheet`() {
        let room = Room.window(1_120)
        #expect([.column, .page].allSatisfy { room.calendarGrid(.resting(in: $0)).isEmpty })
        let way = (0...50).map { Pose.resting(in: .page).with(.sheet, Double($0) / 50) }
        let turn = way.firstIndex { !room.calendarGrid($0).isEmpty } ?? 0
        #expect(way[turn...].allSatisfy { !room.calendarGrid($0).isEmpty })
        #expect(way[(turn - 1)...turn].allSatisfy { room.heights($0).othersSeen == 0 })
        #expect(Room.window(700).calendarGrid(.resting(in: .sheet)).isEmpty)
    }
}
