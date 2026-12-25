import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The heights with the events of an other calendar open.
struct RoomEventsTests {
    private static let sizes = [
        Size(width: 375, height: 647), Size(width: 390, height: 640),
        Size(width: 440, height: 620), Size(width: 402, height: 778),
        Size(width: 440, height: 860), Size(width: 900, height: 1_600),
    ]

    @Test(arguments: sizes, [0.9, 1])
    func `the events stand between narrow rows and a lower strip`(size: Size, text: Double) {
        let room = Room(size: size, text: text)
        let (rest, open) = (room.rest, room.heights(Pose(events: 1)))
        #expect(open.month == rest.month && open.row == room.open(onSite: 1).row)
        #expect(
            open.others == open.month + 2 * open.row && open.rowText == room.open(onSite: 1).rowText
        )
        #expect(
            [open.headline, open.figure, open.line] == [rest.headline, rest.figure, rest.line]
        )
        #expect(open.figureSize == rest.figureSize && open.strip > rest.strip)
        #expect(abs(open.calendars - open.others - 25 * text) < 1e-6)
        let rows = room.eventGrid(Pose(events: 1), in: .week)
        #expect(abs(rows.space.top - open.calendars - 9 * text) < 1e-6)
        #expect(abs(rows.space.bottom - open.strip) < 1e-6)
        #expect(rows.space.left == 20 && rows.space.right == size.width - 20)
    }

    @Test(arguments: zip([620.0, 740, 840, 1_600], [94.0, 110.36, 124, 124]))
    func `the strip below the events is as high as the screen allows`(
        height: Double,
        strip: Double,
    ) {
        let room = Room(size: Size(width: 440, height: height))
        #expect(abs(room.strip(Pose(events: 1)).height - strip) < 0.01)
    }

    @Test
    func `the strip never leaps when the window or the text changes its size`() {
        let strips = { (rooms: [Room]) in rooms.map { $0.strip(Pose(events: 1)).height } }
        let windows = strips(
            stride(from: 640.0, through: 1_000, by: 1)
                .map { Room(size: Size(width: 402, height: $0)) }
        )
        #expect(zip(windows, windows.dropFirst()).allSatisfy { abs($0 - $1) <= 1 })
        let texts = strips(
            stride(from: 0.8, through: 1.3, by: 0.01).map { Room(size: Self.sizes[4], text: $0) }
        )
        #expect(Set(texts).count == 1)
    }

    @Test(arguments: [0.9, 1, 1.45])
    func `rows and columns grow with the text, those of a year with room for the month`(
        text: Double
    ) {
        let room = Room(size: Self.sizes[4], text: text)
        #expect(room.fits)
        for unit in Period.Unit.allCases {
            let rows = room.eventGrid(Pose(events: 1), in: unit)
            let isYear = unit == .year
            #expect(abs(rows.dates - 20 - (isYear ? 88 : 56) * text) < 1e-6)
            #expect(abs(rows.titles - 20 - (isYear ? 100 : 68) * text) < 1e-6)
            #expect(abs(rows.row - 34 * text) < 1e-6 && abs(rows.line - 19 * text) < 1e-6)
            #expect(abs(rows.leastTitle - 90 * text) < 1e-6)
        }
    }

    @Test(arguments: sizes)
    func `the line of the calendars rises evenly and the rows go with it`(size: Size) {
        let room = Room(size: size)
        let ways = stride(from: 0.0, through: 1, by: 0.05).map { Pose(events: $0) }
        let feet = ways.map { room.heights($0).calendars }
        let steps = zip(feet, feet.dropFirst()).map { $0 - $1 }
        #expect(steps.allSatisfy { abs($0 - steps[0]) < 1e-6 && $0 > 0 })
        for (way, foot) in zip(ways, feet) {
            let rows = room.eventGrid(way, in: .week).space
            #expect(abs(rows.top - foot - 9) < 1e-6 && rows.height > 0)
            #expect(foot > room.heights(way).others)
        }
        #expect(room.heights(Pose(events: 1.2)) == room.heights(Pose(events: 1)))
    }

    @Test(arguments: sizes)
    func `the line stays in the middle of its row while anything else opens`(size: Size) {
        let room = Room(size: size)
        for pose in [Pose(), Pose(opening: 0.3), Pose(share: 0.5), Pose(settings: 0.2)] {
            let heights = room.heights(pose)
            #expect(abs(heights.calendars - (heights.others + heights.strip) / 2 - 5) < 1e-6)
        }
    }

    @Test
    func `the events of a calendar come and go with its place in half a second`() {
        let open = Place.Open.other(CalendarID("Training"), .week)
        #expect(Pose.resting(open).events == 1)
        #expect(Pose.resting(.others(.week)).events == 0 && Pose.resting().events == 0)
        var screen = Screen.on(Day(14, 10, 2_026))
        screen.take(.tap(open), at: start)
        let way = screen.pose(at: start + 0.2).events
        let spring = Spring(duration: 0.48, bounce: 0)
        #expect(
            abs(way - spring.state(of: Moving(value: 0, speed: 0), to: 1, after: 0.2).value) < 1e-6
        )
        #expect(screen.pose(at: screen.restsFrom(at: start)).events == 1)
    }
}
