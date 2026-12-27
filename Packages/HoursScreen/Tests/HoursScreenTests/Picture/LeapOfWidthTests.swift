import HoursCore
import Testing

@testable import HoursScreen

/// What is left of a page or of a sheet in a window that has got narrow at once.
struct LeapOfWidthTests {
    private static let poses = [0.0, 0.3, 1]
        .flatMap { sheet in
            [0.01, 0.4, 0.75, 1].map { Pose.resting().with(.page, $0).with(.sheet, sheet) }
        }

    /// Returns the way from the column to a page, or back, with something open.
    private static func way(_ open: Place.Open?) -> [Pose] {
        (0...50).map { Pose.resting(open).with(.page, Double($0) / 50) }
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

    @Test(
        arguments: Array(stride(from: 500.0, through: 664, by: 12)),
        [600.0, 720, 1_000, 1_400, 1_900],
    )
    func `month and year reach neither into each other nor into the days or the strip`(
        width: Double,
        height: Double,
    ) {
        let room = Room.window(Size(width: width, height: height))
        for open in [
            nil, Place.Open.hours(.week), .hours(.month), .hours(.year), .attendance(.month),
        ] {
            for pose in Self.way(open) {
                let (shared, heights) = (Standing(room, pose).shared, room.heights(pose))
                #expect(shared == nil, "\(pose.page)")
                #expect(heights.year.bottom <= heights.strip + 1e-9)
                // The index line has a place only between them.
                let sides = [Period.Unit.month, .year].map { room.columns(pose, of: $0) }
                let index = room.scale(nil).cursor
                let isBetween = sides[0].right < index && index < sides[1].left
                #expect(room.index(pose) == nil || isBetween)
            }
        }
    }

    @Test(arguments: Array(stride(from: 400.0, through: 680, by: 20)), [600.0, 720, 1_000])
    func `the bar of the days on site lies in no row of a day`(width: Double, height: Double) {
        let room = Room.window(Size(width: width, height: height))
        for open in [nil, Place.Open.hours(.week)] {
            for pose in Self.way(open) {
                let (heights, rows) = (room.heights(pose), room.opening(.rows(5), pose))
                // The views let it go in this part of the way.
                guard heights.opened < 0.4 else { continue }
                for day in 0..<5 {
                    let place = rows.position(of: day, after: pose.standing)
                    let isClear = abs(place.level - heights.line) > rows.block / 2 + 2
                    #expect(place.sideways == 0 || isClear, "\(pose.page) \(day)")
                }
            }
        }
    }

    @Test(arguments: [440.0, 560, 620], [Place.Open.attendance(.week), .attendance(.month)])
    func `days on site that are open leave the hours their room until the days are away`(
        width: Double,
        open: Place.Open,
    ) {
        let room = Room.window(width)
        let page = Pose.resting(open, in: .page)
        #expect(room.columns(page) == room.columns(.resting(in: .page)))
        #expect(room.columns(page.with(.page, 0)) == room.columns(.resting(open)))
    }

    @Test
    func `the views know how far the week is open as in a column`() {
        let (narrow, wide) = (Room.window(440), Room.window(700))
        let week = Pose.resting(.hours(.week))
        for room in [narrow, wide] {
            #expect(
                [0.0, 0.3, 1].allSatisfy { room.heights(week.with(.opening, $0)).opened == $0 }
            )
        }
        #expect(wide.heights(week.with(.page, 1)).opened == 0)
        #expect(narrow.heights(.resting(in: .page)).opened == 1)
        #expect(abs(wide.heights(week.with(.page, 0.7)).opened - 0.3) < 1e-9)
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
