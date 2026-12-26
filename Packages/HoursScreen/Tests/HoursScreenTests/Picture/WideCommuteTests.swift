import HoursCore
import Testing

@testable import HoursScreen

/// The time with the commute in a page and in a sheet, and the room that it has there.
struct WideCommuteTests {
    private static let pages = [
        Size(width: 680, height: 600), Size(width: 860, height: 600),
        Size(width: 756, height: 944), Size(width: 1_039, height: 1_400),
    ]
    private static let sheets = [
        Size(width: 1_120, height: 720), Size(width: 1_512, height: 944),
        Size(width: 2_560, height: 1_400),
    ]
    private static let lowSheets = [
        Size(width: 1_040, height: 600), Size(width: 1_120, height: 660),
    ]
    private static let lengths = [Period.Unit.month, .year]
    private static let training = CalendarID("Training")

    /// Returns the pose of a window at rest with something open.
    private func pose(_ room: Room, _ open: Place.Open? = nil, onSite: Double = 1) -> Pose {
        Pose.resting(open, in: room.arrangement).with(.onSite, onSite)
    }

    /// Returns the row of a month or of a year.
    private func row(_ heights: Heights, _ unit: Period.Unit) -> RowHeights {
        unit == .month ? heights.month : heights.year
    }

    @Test(arguments: pages + sheets + lowSheets)
    func `that of the week always stands below its figure, clear of the times`(window: Size) {
        let room = Room.window(window)
        let opens: [Place.Open?] = [
            nil, .hours(.week), .hours(.month), .hours(.year), .attendance(.week), .remaining,
            .other(Self.training, .week), .others(.month),
        ]
        for open in opens {
            let pose = pose(room, open)
            let place = room.placeOfCommute(in: .week, pose)
            #expect(place.opacity == 1 && place.besideName == 0)
            #expect(abs(place.foot - room.heights(pose).figure - 20) < 1e-9)
            // A text of 13 is not as high as 10 above its foot.
            let times = room.opening(.rows(5), pose).top - 13
            #expect(times - 10 - place.foot > 4)
        }
        #expect(room.placeOfCommute(in: .week, pose(room, onSite: 0)).opacity == 0)
    }

    @Test(arguments: pages, lengths)
    func `in a page the strip gives both rows a line more while one of them is open`(
        window: Size,
        unit: Period.Unit,
    ) {
        let room = Room.window(window)
        let (rest, open) = (room.heights(pose(room)), room.heights(pose(room, .hours(unit))))
        #expect(abs(open.strip - rest.strip - 16) < 1e-9 && open.base == rest.base)
        for (row, still) in [(open.month, rest.month), (open.year, rest.year)] {
            #expect(abs(row.bottom - open.strip) < 1e-9 && row.top == still.top)
            #expect(
                [row.name, row.figure, row.bar, row.note] == [
                    still.name, still.figure, still.bar, still.note,
                ]
            )
        }
        #expect(open.others == rest.others && open.othersEnd == rest.othersEnd)
        let place = room.placeOfCommute(in: unit, pose(room, .hours(unit)))
        let row = row(open, unit)
        #expect(place.opacity == 1 && place.besideName == 0 && place.note == 1)
        #expect(abs(place.foot - row.top - row.bar - 39) < 1e-9)
        // It has as much air above the strip as the note of the row has at rest.
        #expect(abs(row.bottom - place.foot - rest.month.height + rest.month.note) < 1e-9)
        // Without days on site nothing gets out of its place.
        let without = [nil, Place.Open.hours(unit)].map { room.heights(pose(room, $0, onSite: 0)) }
        #expect(without[0] == without[1])
    }

    @Test(arguments: pages, lengths)
    func `the weeks of a page keep their width while the strip gets lower`(
        window: Size,
        unit: Period.Unit,
    ) {
        let room = Room.window(window)
        let ways = (0...20)
            .map { step in
                room.stripSpace(
                    pose(room).with(unit == .month ? .monthOpen : .yearOpen, Double(step) / 20)
                )
            }
        #expect(ways[20].frame.height < ways[0].frame.height)
        #expect(ways.allSatisfy { $0.week == ways[0].week && $0.cursor == ways[0].cursor })
        #expect(ways.allSatisfy { $0.weekInYear == ways[0].weekInYear })
    }

    @Test(arguments: sheets)
    func `in a sheet that of the month stands below its bar, and the frame goes around it`(
        window: Size
    ) {
        let room = Room.window(window)
        let (rest, open) = (pose(room), pose(room, .hours(.month)))
        let (month, still) = (room.heights(open).month, room.heights(rest).month)
        let place = room.placeOfCommute(in: .month, open)
        #expect(place.opacity == 1 && place.besideName == 0 && place.note == 1)
        #expect(abs(place.foot - month.top - month.bar - 20) < 1e-9)
        #expect(abs(month.height - month.bar - 26) < 1e-9)
        #expect(abs(still.height - still.bar - 14) < 1e-9)
        #expect(month.top == still.top && month.bar == still.bar)
        // It ends above the days, on whose first line the year begins.
        #expect(month.bottom < room.opening(.rows(5), open).top - 8)
        // Nothing else moves.
        let (all, restful) = (room.heights(open), room.heights(rest))
        #expect(all.year == restful.year && all.strip == restful.strip)
        // The days on site of the month have the frame of those of the week.
        #expect(room.heights(pose(room, .attendance(.month))).month == still)
        #expect(room.heights(pose(room, .hours(.month), onSite: 0)).month == still)
    }

    @Test(arguments: sheets)
    func `in a sheet the year stands higher for it at all times`(window: Size) {
        let room = Room.window(window)
        let without = room.heights(pose(room, onSite: 0)).year
        for open in [nil, Place.Open.hours(.year), .attendance(.year), .hours(.month)] {
            let year = room.heights(pose(room, open)).year
            #expect(year.top == without.top && year.height == without.height)
            for part in [\RowHeights.name, \.figure, \.bar, \.note] {
                #expect(abs(without[keyPath: part] - year[keyPath: part] - 10) < 1e-9)
            }
            // With this line below them its texts are in the middle of both rows.
            let head = year.figure - year.figureSize * 0.727 - 14 - 12
            #expect(abs(head - (year.height - year.bar - 20)) < 1e-9 && head > 6)
        }
        let place = room.placeOfCommute(in: .year, pose(room, .hours(.year)))
        let year = room.heights(pose(room, .hours(.year))).year
        #expect(place.opacity == 1 && place.besideName == 0 && place.note == 1)
        #expect(abs(place.foot - year.top - year.bar - 20) < 1e-9 && place.foot + 6 < year.bottom)
    }

    @Test(arguments: lowSheets)
    func `where two days are too low, that of the year takes the place of the note`(window: Size) {
        let room = Room.window(window)
        let (with, without) = (pose(room, .hours(.year)), pose(room, .hours(.year), onSite: 0))
        #expect(room.heights(with).year == room.heights(without).year)
        #expect(room.heights(with).year.height < 88)
        let place = room.placeOfCommute(in: .year, with)
        #expect(place.opacity == 0 && place.besideName == 1 && place.note == 0)
        // The month has its line everywhere.
        let month = room.placeOfCommute(in: .month, pose(room, .hours(.month)))
        #expect(month.opacity == 1 && month.besideName == 0 && month.note == 1)
    }

    @Test(arguments: [1_040.0, 1_120, 1_512])
    func `nothing jumps while the edge below a sheet is moved, and it is always seen`(
        width: Double
    ) {
        let steps = stride(from: 548.0, through: 900, by: 1)
            .map { height in
                let room = Room.window(Size(width: width, height: height + 52))
                let pose = pose(room, .hours(.year))
                return (room.heights(pose).year, room.placeOfCommute(in: .year, pose))
            }
        for (year, place) in steps {
            #expect(abs(place.opacity + place.besideName - 1) < 1e-9)
            // Both never stand in the one place at the end of the line of the name.
            #expect(place.besideName == 0 || place.note == 0)
            #expect(year.figure - year.figureSize * 0.727 - 14 - 12 > -4)
            // Nothing of it is seen below the bars before the frame around it has gone past it.
            #expect(place.opacity == 0 || year.bottom - place.foot > 5)
        }
        for ((year, place), (next, other)) in zip(steps, steps.dropFirst()) {
            #expect(abs(year.top + year.bar - next.top - next.bar) < 2)
            #expect(abs(place.besideName - other.besideName) < 0.2)
            #expect(abs(place.note - other.note) < 0.2)
        }
        #expect(steps.first?.1.besideName == 1 && steps.last?.1.opacity == 1)
    }

    @Test(arguments: [pages[1], sheets[0]], lengths)
    func `it is not there while days on site or a calendar have the place of the hours`(
        window: Size,
        unit: Period.Unit,
    ) {
        let room = Room.window(window)
        let rest = room.heights(pose(room))
        for open in [
            .attendance(unit), .other(Self.training, unit), .attendance(.week), nil,
        ] as [Place.Open?] {
            #expect(room.heights(pose(room, open)) == rest)
            let place = room.placeOfCommute(in: unit, pose(room, open))
            #expect(place.opacity == 0 && place.besideName == 0)
        }
        // Behind the list and the titles of the work the hours are read, for neither is there.
        let hours = pose(room, .hours(unit))
        let place = room.placeOfCommute(in: unit, hours)
        #expect(place.opacity == 1)
        for open in [Place.Open.others(unit), .work(unit)] {
            #expect(room.heights(pose(room, open)) == room.heights(hours))
            #expect(room.placeOfCommute(in: unit, pose(room, open)) == place)
        }
    }
}
