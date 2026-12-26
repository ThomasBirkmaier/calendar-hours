import HoursCore
import Testing

@testable import HoursScreen

/// The line between month and year, and between both leaves, on its ways.
struct IndexLineTests {
    private func line(_ pose: Pose, in room: Room) -> Mark.Line? {
        if case .line(let line) = room.index(pose)?.form { line } else { nil }
    }

    @Test(arguments: [
        Size(width: 756, height: 944), Size(width: 1_120, height: 720),
        Size(width: 2_560, height: 1_400),
    ])
    func `the index line ends in the cursor of the strip`(window: Size) throws {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let (heights, line) = (room.heights(pose), try #require(line(pose, in: room)))
        #expect(abs(line.start.left - room.scale(nil).cursor) <= 0.5)
        #expect(line.start.left == line.end.left && abs(line.end.top - heights.strip) <= 0.5)
        // In a page it stands beside month and year only, in a sheet it goes up to the toolbar.
        let top = room.arrangement == .page ? heights.month.top : 0
        #expect(abs(line.start.top - top) <= 0.5)
        #expect(room.index(pose)?.tone == .line && room.index(pose)?.opacity == 1)
        #expect(room.index(.resting()) == nil)
    }

    @Test(arguments: [600.0, 720, 944, 1_400], [1_040.0, 1_512, 2_560])
    func `the index line never runs through the days`(height: Double, width: Double) throws {
        let room = Room.window(Size(width: width, height: height))
        let ways = (0...100).map { Pose.resting(in: .page).with(.sheet, Double($0) / 100) }
        let lines = try ways.map { try #require(line($0, in: room)) }
        for (pose, line) in zip(ways, lines) {
            let isBeside = room.columns(pose).right < line.start.left
            #expect(isBeside || line.start.top >= room.opening(.rows(5), pose).bottom)
            #expect(room.columns(pose, of: .year).left > line.start.left)
        }
        for (one, next) in zip(lines, lines.dropFirst()) {
            #expect(abs(one.start.top - next.start.top) < height / 12)
        }
    }
}
