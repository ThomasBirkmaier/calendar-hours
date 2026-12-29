import HoursCore
import Testing

@testable import HoursScreen

/// Where the text of the settings stands in a window, and the line at the edge that uncovers it.
struct SettingsSpaceTests {
    private static let sheet = Room.window(1_120)
    private static let page = Room.window(756)

    /// Returns the pose with the settings open a part of the way.
    private func pose(_ room: Room, _ part: Double = 1) -> Pose {
        .resting(in: room.arrangement).with(.settings, part)
    }

    @Test(arguments: Array(stride(from: 548.0, through: 1_200, by: 16)))
    func `all sentences fit with the links at every height of a sheet`(height: Double) {
        let room = Room.window(Size(width: 1_120, height: height + 52))
        let space = room.settingsSpace(pose(room))
        #expect(space.columns.count == 1 && 33...50 ~= space.line)
        #expect(space.columns[0].height + 6 >= 8 * space.line + 42)
        #expect(space.columns[0].left > Self.sheet.columns(pose(room)).right)
        #expect(space.columns[0].top == 4)
        #expect((space.line * 2).rounded() == space.line * 2)
    }

    @Test(arguments: Array(stride(from: 548.0, through: 1_200, by: 16)))
    func `in a page they stand in two halves below the figure of the week`(height: Double) {
        let room = Room.window(Size(width: 756, height: height + 52))
        let (space, heights) = (room.settingsSpace(pose(room)), room.heights(pose(room)))
        #expect(space.columns.count == 2 && 33...50 ~= space.line)
        for (box, unit) in zip(space.columns, [Period.Unit.month, .year]) {
            #expect(box.height + 6 >= 4 * space.line + 42)
            #expect(abs(box.top - heights.line - 16) < 1e-9)
            let columns = room.columns(pose(room), of: unit)
            #expect(box.left == columns.left && abs(box.right - columns.right) < 1e-9)
        }
    }

    @Test(arguments: [Room.window(440), Room(size: Size(width: 402, height: 778))])
    func `in a column and on a phone the text stands above all three lines`(room: Room) {
        for part in [0, 0.05, 0.275, 0.5, 1] {
            let space = room.settingsSpace(pose(room, part))
            #expect(space.columns == [room.sentences] && space.line == room.sentenceLine)
            #expect(space.edge == room.heights(pose(room, part)).headline - 18)
            #expect(abs(space.seen - min(max((part - 0.05) / 0.45, 0), 1)) < 1e-9)
            #expect(room.curtain(pose(room, part)) == nil)
        }
    }

    @Test(arguments: [Pose.Part.page, .sheet])
    func `on the way to another arrangement it goes where it stands and comes where it will`(
        part: Pose.Part
    ) {
        let room = Self.sheet
        let start = Pose.resting(in: part == .page ? .column : .page).with(.settings, 1)
        let spaces = (0...400).map { room.settingsSpace(start.with(part, Double($0) / 400)) }
        #expect(spaces[0].seen == 1 && spaces[400].seen == 1)
        #expect(spaces[0].columns.count != spaces[400].columns.count)
        for (last, next) in zip(spaces, spaces.dropFirst()) {
            #expect(last.columns == next.columns || last.seen == 0 && next.seen < 0.05)
            #expect(abs(last.seen - next.seen) < 0.05)
        }
    }

    @Test
    func `a line marks the edge that uncovers it while the days of a page are pressed together`()
        throws
    {
        let room = Self.page
        #expect(room.curtain(pose(room, 0)) == nil && room.curtain(pose(room)) == nil)
        for part in [0.1, 0.5, 0.9] {
            let mark = try #require(room.curtain(pose(room, part)))
            guard case .line(let line) = mark.form else {
                Issue.record("The edge is no line.")
                return
            }
            let edge = room.settingsSpace(pose(room, part)).edge
            #expect(abs(line.start.top - edge) <= 0.5 && line.start.top == line.end.top)
            let above = room.rows(of: 5, pose(room, part)).top - edge
            #expect(0..<30 * (1 - part) ~= above)
            #expect(line.start.left < line.end.left && abs(mark.opacity - 1) < 1e-9)
        }
        for part in [0.0, 0.5, 1] {
            #expect(Self.sheet.curtain(pose(Self.sheet, part)) == nil)
        }
    }

    @Test
    func `each arrangement gives way with other parts`() {
        for part in [0, 0.3, 1] {
            let way = { (room: Room) in room.settingsWay(pose(room, part)) }
            let ways = [Room.window(440), Self.page, Self.sheet].map(way)
            #expect(ways.map(\.week) == [part, 0, 0])
            #expect(ways.map(\.periods) == [part, 0, part])
            #expect(ways.map(\.days) == [0, part, 0])
        }
    }
}
