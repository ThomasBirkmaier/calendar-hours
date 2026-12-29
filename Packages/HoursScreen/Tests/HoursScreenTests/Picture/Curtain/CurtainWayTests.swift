import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The way of the figures as the settings of a window open and uncover their text.
struct CurtainWayTests {
    private static let sheets = [
        Size(width: 1_040, height: 600), Size(width: 1_120, height: 720),
        Size(width: 1_512, height: 944), Size(width: 1_700, height: 1_252),
    ]
    private static let pages = [
        Size(width: 680, height: 600), Size(width: 756, height: 720),
        Size(width: 860, height: 640), Size(width: 1_000, height: 1_252),
    ]
    private static let opens: [Place.Open?] = [
        nil, .hours(.month), .hours(.year), .attendance(.week), .attendance(.month), .remaining,
    ]
    private static let parts = (0...200).map { Double($0) / 200 }

    /// Returns the poses in which the settings open above something, as far as they are open.
    private func poses(_ room: Room, _ open: Place.Open?) -> [Pose] {
        let rest = Pose.resting(open, in: room.arrangement)
        return Self.parts.map { rest.with(.settings, $0) }
    }

    @Test(arguments: sheets + pages)
    func `nothing jumps and nothing passes over something else`(size: Size) {
        let room = Room.window(size)
        for open in Self.opens {
            let stands = poses(room, open).map { Standing(room, $0) }
            #expect(stands.compactMap(\.shared).isEmpty, "\(open.debugDescription)")
            let jumps = zip(stands, stands.dropFirst()).compactMap { $0.jump(to: $1, most: 6) }
            #expect(jumps.isEmpty, "\(open.debugDescription)")
        }
    }

    @Test(arguments: sheets)
    func `in a sheet only month and year sink, on a strip that gives way where it has to`(
        size: Size
    ) {
        let room = Room.window(size)
        for open in Self.opens {
            let (rest, low) = (poses(room, open)[0], poses(room, open)[200])
            let (before, after) = (room.heights(rest), room.heights(low))
            #expect(after.figure == before.figure && after.line == before.line)
            #expect(after.figureSize == before.figureSize && after.headline == before.headline)
            #expect(room.rows(of: 5, low).top == room.rows(of: 5, rest).top)
            #expect(room.columns(low, of: .month) == room.columns(rest, of: .month))
            #expect(after.month.bottom == after.year.top)
            #expect(abs(after.strip - after.year.bottom - 8) < 1e-9 && after.othersSeen == 0)
            #expect(after.month.height == after.year.height)
            #expect(32...52 ~= after.month.height && after.month.nameSize == 17)
            #expect(after.strip >= before.strip && room.strip(low).height >= 110 - 1e-9)
        }
    }

    @Test(arguments: pages)
    func `in a page the days are pressed together on the rows, which keep their height`(size: Size)
    {
        let room = Room.window(size)
        for open in Self.opens {
            let poses = poses(room, open)
            let (before, after) = (room.heights(poses[0]), room.heights(poses[200]))
            #expect(abs(after.figure - before.figure) < 1e-9)
            #expect(abs(after.line - before.line) < 1e-9)
            #expect(after.month.height == before.month.height && after.month.top == after.year.top)
            #expect(after.strip >= before.strip && room.strip(poses[200]).height >= 110 - 1e-9)
            #expect(room.rows(of: 5, poses[200]).row == 0)
            let ends = poses.map { pose in
                let rows = room.rows(of: 5, pose)
                return room.heights(pose).month.top - rows.top - rows.row * 5
            }
            #expect(ends.allSatisfy { $0 >= -1e-9 } && abs(ends[200]) < 1e-9)
        }
    }

    @Test(arguments: sheets + pages)
    func `the text is never uncovered below a row, and in the end all of it is`(size: Size) {
        let room = Room.window(size)
        for open in Self.opens {
            let poses = poses(room, open)
            for pose in poses {
                let space = room.settingsSpace(pose)
                let rows = room.arrangement == .page ? room.rows(of: 5, pose).top : .infinity
                #expect(space.edge <= room.heights(pose).month.top + 1e-9)
                #expect(space.edge <= rows + 1e-9)
            }
            let edges = poses.map { room.settingsSpace($0).edge }
            #expect(zip(edges, edges.dropFirst()).allSatisfy { $0 <= $1 + 1e-9 })
            #expect(room.settingsSpace(poses[0]).seen == 0)
            let (space, heights) = (room.settingsSpace(poses[200]), room.heights(poses[200]))
            #expect(space.seen == 1)
            #expect(space.columns.allSatisfy { abs($0.bottom - space.edge) < 1e-9 })
            #expect(abs(space.edge - heights.month.top) < 1e-9)
        }
    }
}
