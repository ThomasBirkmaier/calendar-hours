import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The heights with the events of an other calendar open, and the sheet with those of a day.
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
        #expect(open.month == rest.month && open.row == room.open.row)
        #expect(open.others == open.month + 2 * open.row && open.rowText == room.open.rowText)
        #expect(
            [open.headline, open.figure, open.line] == [rest.headline, rest.figure, rest.line]
        )
        #expect(open.figureSize == rest.figureSize && open.strip > rest.strip)
        #expect(abs(open.calendars - open.others - 25 * text) < 1e-6)
    }

    @Test(arguments: zip(sizes, [3.5, 3.5, 2.5, 4.5, 5.5]))
    func `half a row more shows that a list goes on`(size: Size, rows: Double) {
        let room = Room(size: size)
        let list = room.eventRows(Pose(events: 1), in: .week)
        #expect(list.row == 34 && abs(list.space.height / list.row - rows) < 1e-6)
        let strip = room.strip(Pose(events: 1))
        #expect(strip.height >= 94 && strip.height < 124 + 34)
        #expect(abs(list.space.bottom - strip.top) < 1e-6)
        #expect(list.space.left == 20 && list.space.right == size.width - 20)
    }

    @Test
    func `the dates of a year have room for their month`() {
        let room = Room(size: Self.sizes[3])
        let columns = Period.Unit.allCases.map { unit in
            let rows = room.eventRows(Pose(events: 1), in: unit)
            return [rows.dates, rows.titles]
        }
        #expect(columns == [[76, 88], [76, 88], [108, 120]])
    }

    @Test(arguments: sizes)
    func `the line of the calendars rises evenly and the rows go with it`(size: Size) {
        let room = Room(size: size)
        let ways = stride(from: 0.0, through: 1, by: 0.05).map { Pose(events: $0) }
        let feet = ways.map { room.heights($0).calendars }
        let steps = zip(feet, feet.dropFirst()).map { $0 - $1 }
        #expect(steps.allSatisfy { abs($0 - steps[0]) < 1e-6 && $0 > 0 })
        for (way, foot) in zip(ways, feet) {
            let rows = room.eventRows(way, in: .week).space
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
    func `the events of a calendar come and go with its place`() {
        let open = Place.Open.other(CalendarID("Training"), .week)
        #expect(Pose.resting(open).events == 1)
        #expect(Pose.resting(.others(.week)).events == 0 && Pose.resting().events == 0)
        var screen = Screen.on(Day(14, 10, 2_026))
        screen.take(.tap(open), at: start)
        let way = screen.pose(at: start + 0.2).events
        #expect(way > 0 && way < 1)
        #expect(screen.pose(at: screen.restsFrom(at: start)).events == 1)
    }

    @Test(arguments: sizes, 5...7)
    func `the events of a day lie beside its row, on the side with more days`(
        size: Size,
        days: Int,
    ) {
        let room = Room(size: size)
        let opening = room.opening(days: days)
        for index in 0..<days {
            let sheet = room.sheet(ofDay: index, of: days, lines: 3)
            let middle = opening.middle(of: index)
            let isBelow = index < days - index
            let edge = isBelow ? sheet.top - middle : middle - sheet.bottom
            #expect(abs(edge - opening.block / 2 - 5) < 1e-6)
            #expect(abs(sheet.height - 78) < 1e-6)
            #expect(sheet.left == 82 && sheet.right == size.width - 8)
        }
    }

    @Test(arguments: sizes)
    func `a sheet with many events ends below the figures and above the strip`(size: Size) {
        let room = Room(size: size)
        let sheets = (0..<5).map { room.sheet(ofDay: $0, of: 5, lines: 90) }
        #expect(sheets.prefix(3).allSatisfy { abs($0.bottom - room.open.strip + 6) < 1e-6 })
        #expect(sheets.suffix(2).allSatisfy { abs($0.top - room.open.figure - 15) < 1e-6 })
        // An ordinary day has a way to work and back and some events between them.
        #expect(sheets.allSatisfy { $0.height >= 6 * 22 + 12 })
    }
}
