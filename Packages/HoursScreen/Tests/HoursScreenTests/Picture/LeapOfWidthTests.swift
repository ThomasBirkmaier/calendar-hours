import HoursCore
import Testing

@testable import HoursScreen

/// What is left of a page or of a sheet in a window that has got narrow at once.
struct LeapOfWidthTests {
    private static let poses = [0.0, 0.3, 1]
        .flatMap { sheet in
            [0.01, 0.4, 0.75, 1].map { Pose.resting().with(.page, $0).with(.sheet, sheet) }
        }

    @Test(arguments: poses)
    func `a narrow window has a week that closes in the place of a page`(pose: Pose) {
        let room = Room.window(Size(width: 440, height: 720))
        let week = Pose.resting().with(.opening, pose.page)
        let (heights, open) = (room.heights(pose), room.heights(week))
        #expect(room.columns(pose, of: .year) == room.columns(week))
        #expect(abs(heights.month.top - open.month.top) < 1e-9)
        #expect(abs(heights.year.top - open.year.top) < 1e-9)
        let ways = [pose, week].map { room.opening(.rows(5), $0) }
        #expect(ways[0] == ways[1])
    }

    @Test(arguments: [0.0, 174, 400, 519, 600, 859, 940], [0.0, 548, 2_000])
    func `a window of any size stands on numbers`(width: Double, height: Double) {
        let room = Room(size: Size(width: width, height: height), hasTitleBar: true)
        for pose in Self.poses {
            let (heights, scale) = (room.heights(pose), room.stripSpace(pose))
            #expect(heights.figureSize >= 0 && heights.month.top.isFinite)
            #expect(heights.strip <= heights.base && scale.week >= 48)
            #expect(room.index(pose).map(\.isSeen) != false)
            #expect(room.opening(.rows(7), pose).row.isFinite)
        }
    }
}
