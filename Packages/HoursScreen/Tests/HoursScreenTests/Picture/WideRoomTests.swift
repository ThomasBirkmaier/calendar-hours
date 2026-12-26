import HoursCore
import Testing

@testable import HoursScreen

/// Where the parts of a page and of a sheet stand to one another at rest.
struct WideRoomTests {
    private static let pages = [
        Size(width: 680, height: 600), Size(width: 860, height: 600),
        Size(width: 756, height: 944), Size(width: 1_039, height: 1_400),
    ]
    private static let sheets = [
        Size(width: 1_040, height: 600), Size(width: 1_120, height: 720),
        Size(width: 1_512, height: 944), Size(width: 2_560, height: 1_400),
    ]

    @Test(arguments: pages)
    func `month and year stand side by side on the strip of a page`(window: Size) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let heights = room.heights(pose)
        let ways = [Period.Unit.week, .month, .year].map { room.columns(pose, of: $0) }
        let index = room.scale(nil).cursor
        #expect(heights.month == heights.year && heights.month.bottom == heights.strip)
        // Each has its half beside the index line, between the margins of the week.
        #expect(ways[1].left == ways[0].left && ways[2].right == ways[0].right)
        #expect(ways[1].right < index && index - ways[1].right == ways[2].left - index)
        // The calendars have a line over the whole width between the days and them.
        let others = room.others(pose)
        #expect(others.left == ways[0].left && others.right == ways[0].right)
        #expect(others.bottom == heights.month.top)
        #expect(room.opening(.rows(5), pose).bottom < others.top)
        #expect((others.top...others.bottom).contains(heights.calendars))
    }

    @Test(arguments: sheets)
    func `the right leaf of a sheet stands on the lines of the week`(window: Size) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let heights = room.heights(pose)
        let days = room.opening(.rows(5), pose)
        let ways = [Period.Unit.week, .month, .year].map { room.columns(pose, of: $0) }
        let (month, year) = (heights.month, heights.year)
        #expect(abs(month.top + month.name - heights.headline) < 1e-9)
        #expect(abs(month.top + month.figure - heights.figure) < 1e-9)
        #expect(abs(month.top + month.bar - heights.line) < 1e-9)
        // Two days for the year and three for the calendars.
        #expect(abs(year.top - days.top) < 1e-9)
        #expect(abs(year.bottom - days.top - 2 * days.row) < 1e-9)
        #expect(abs(heights.others - year.bottom) < 1e-9)
        #expect(abs(heights.othersEnd - days.top - 5 * days.row) < 1e-9)
        #expect(month.stacked == 1 && year.stacked == 1)
        #expect(month.targetSize >= 17 && year.targetSize >= 17)
        // Both leaves have the same air beside the index line, and the same beside the window.
        #expect(ways[1] == ways[2])
        let index = room.scale(nil).cursor
        #expect(abs(index - ways[0].right - (ways[1].left - index)) <= 1)
        #expect(abs(ways[0].left - (window.width - ways[1].right)) <= 1)
        #expect(room.others(pose).left == ways[1].left)
    }

    @Test(arguments: pages + sheets)
    func `more days share the height of five`(window: Size) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let heights = room.heights(pose)
        let ways = [5, 6, 7].map { room.opening(.rows($0), pose) }
        #expect(ways.allSatisfy { $0.top == ways[0].top && $0.row >= 22 })
        #expect(ways[2].row < ways[0].row && ways[2].block < ways[2].row)
        #expect(ways.allSatisfy { $0.bottom <= heights.strip })
    }

    @Test(arguments: pages + sheets, [1.0, 0])
    func `nothing moves above the strip for what opens on it`(window: Size, onSite: Double) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement).with(.onSite, onSite)
        let heights = room.heights(pose)
        let (columns, days) = (room.columns(pose), room.opening(.rows(5), pose))
        // With days on site only the time with the commute asks for room, see WideCommuteTests.
        let hours = onSite == 0 ? [Place.Open.hours(.month), .hours(.year)] : []
        for open in hours + [
            .hours(.week), .attendance(.week), .remaining, .others(.week),
            .other(CalendarID("Training"), .month),
        ] {
            let opened = Pose.resting(open, in: room.arrangement).with(.onSite, onSite)
            #expect(room.heights(opened) == heights && room.columns(opened) == columns)
            #expect(room.opening(.rows(5), opened) == days)
        }
    }

    @Test(arguments: pages + sheets)
    func `[SR-07caefd9bcf7/AK-wqmj] without days on site the hours go to the end of each leaf`(
        window: Size
    ) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let heights = room.heights(pose)
        for unit in [Period.Unit.week, .month, .year] {
            let with = room.columns(pose, of: unit)
            let ways = (0...100)
                .map { room.columns(pose.with(.onSite, 1 - Double($0) / 100), of: unit) }
            // They fade where they are, and only then the hours take their room.
            for columns in ways {
                #expect(abs(columns.share - with.share) + abs(columns.line - with.line) < 1e-9)
                #expect(columns.seen == 0 || abs(columns.hours - with.hours) < 1e-9)
            }
            #expect(
                with.seen == 1 && ways[45].seen < 0.01 && abs(ways[100].hours - with.right) < 1e-9
            )
            #expect(zip(ways, ways.dropFirst()).allSatisfy { $0.hours < $1.hours + 1e-9 })
        }
        // The figure gets a tenth larger from its foot, as far as the title bar allows it.
        let alone = room.heights(pose.with(.onSite, 0))
        #expect(alone.figureSize > heights.figureSize * 1.05)
        #expect(alone.figureSize <= heights.figureSize * 1.1 + 1e-9)
        #expect(alone.figure - alone.figureSize * 0.727 >= 3 - 1e-9)
    }
}
