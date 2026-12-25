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
        }
        #expect(abs(cells[1].left - cells[0].right - 28) < 1e-9)
        #expect(abs(cells[1].right - place.right) < 1e-9)
        let days = room.rows(of: 5, pose)
        for (cell, day) in zip([cells[0], cells[2], cells[4]], 2...4) {
            #expect(abs(cell.top - days.top - Double(day) * days.row) < 1e-6)
            #expect(abs(cell.height - days.row) < 1e-6)
        }
    }
}
