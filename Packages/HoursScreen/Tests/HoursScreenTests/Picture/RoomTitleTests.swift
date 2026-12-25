import HoursCore
import Testing

@testable import HoursScreen

/// The name of a month and of a year before its hours, with letters of 0.6 of their size.
struct RoomTitleTests {
    private let scenario = Scenario()

    /// Returns the names of a September and its year before hours with a width.
    private func titles(_ hours: Double, in room: Room, _ pose: Pose) -> [String] {
        let day = Day(16, 9, 2_026)
        return [Period.Unit.month, .year]
            .map { unit in
                room.title(
                    of: scenario.row(unit, of: day),
                    before: hours,
                    pose,
                    width: Ruler.width(of:_:),
                )
            }
    }

    @Test
    func `side by side a long name gets short before it comes too near to the hours`() {
        let room = Room.window(860)
        let pose = Pose.resting(in: .page)
        let (row, columns) = (room.heights(pose).month, room.columns(pose, of: .month))
        // “September” has nine letters.
        let most = columns.hours - columns.left - 28 - 9 * row.nameSize * 0.6
        #expect(titles(most - 0.01, in: room, pose) == ["September", "2026"])
        #expect(titles(most + 0.01, in: room, pose) == ["Sep", "2026"])
    }

    @Test
    func `in the column and on the sheet the whole name stands`() {
        let column = titles(200, in: .window(440), .resting())
        #expect(column == ["September", "2026"] && titles(200, in: .usual, .resting()) == column)
        #expect(titles(400, in: .window(1_120), .resting(in: .sheet)) == column)
    }
}
