import HoursCore
import Testing

@testable import HoursScreen

/// The room for the time with the commute at the foot of opened hours.
struct RoomOfCommuteTests {
    /// The heights on a screen, as the design gives them to a tenth.
    struct Screen: Sendable {
        let room: Room
        /// The upper edge of the first day of the opened week.
        let firstDay: Double
        /// The strip below the opened week and below the opened hours of a month or a year.
        let week: Double
        let others: Double

        init(
            _ width: Double,
            _ height: Double,
            text: Double,
            _ firstDay: Double,
            _ week: Double,
            _ others: Double,
        ) {
            room = Room(size: Size(width: width, height: height), text: text)
            (self.firstDay, self.week, self.others) = (firstDay, week, others)
        }
    }

    private static let screens = [
        Screen(375, 647, text: 1, 132.5, 78.9, 155.6),
        Screen(375, 729, text: 1, 135.9, 125.5, 178.7),
        Screen(375, 729, text: 1.235, 163, 74.1, 175),
        Screen(393, 759, text: 1, 136.7, 143, 187.2),
        Screen(402, 778, text: 1, 137.3, 153.7, 192.5),
        Screen(440, 956, text: 1, 146.8, 298.2, 210),
    ]
    private static let lengths: [Period.Unit] = [.month, .year]

    /// Returns the height of the strip while something is open, with days on site or without them.
    private func strip(_ room: Room, _ open: Place.Open, onSite: Double) -> Double {
        room.strip(.resting(open).with(.onSite, onSite)).height
    }

    @Test(arguments: screens)
    func `on every screen the first day and the strip stand where the design has them`(
        screen: Screen
    ) {
        let (room, line) = (screen.room, 16 * screen.room.text)
        #expect(abs(room.opening(.rows(5)).top - screen.firstDay) < 0.05)
        #expect(abs(strip(room, .hours(.week), onSite: 1) - screen.week) < 0.05)
        // Without days on site everything has the place that it had without this line.
        let without = Pose().with(.onSite, 0)
        #expect(abs(room.opening(.rows(5), without).top - screen.firstDay + line) < 0.05)
        #expect(abs(strip(room, .hours(.week), onSite: 0) - screen.week - line) < 0.05)
        for unit in Self.lengths {
            #expect(abs(strip(room, .hours(unit), onSite: 1) - screen.others) < 0.05)
            #expect(abs(strip(room, .hours(unit), onSite: 0) - screen.others - line) < 0.05)
        }
    }

    @Test(arguments: [0.8, 1, 1.235, 1.5], 5...7)
    func `the strip gives the room, and no day of the week gets lower`(text: Double, days: Int) {
        for height in stride(from: 620.0, through: 1_100, by: 40) {
            let room = Room(size: Size(width: 440, height: height), text: text)
            let (with, without) =
                (room.opening(.rows(days)), room.opening(.rows(days), Pose().with(.onSite, 0)))
            #expect(with.row == without.row && with.block == without.block)
            #expect(abs(with.top - without.top - 16 * text) < 1e-6)
            let ways = [1, 0].map { room.open(onSite: $0).strip }
            #expect(abs(ways[0] - ways[1] - 16 * text) < 1e-6)
        }
    }

    @Test(arguments: lengths, [1, 1.4])
    func `the row of the open hours gets higher at its foot, and all below it goes down`(
        unit: Period.Unit,
        text: Double,
    ) {
        let room = Room(size: Size(width: 440, height: 860), text: text)
        let (rest, open) = (room.rest, room.heights(.resting(.hours(unit))))
        let (row, still) = unit == .month ? (open.month, rest.month) : (open.year, rest.year)
        #expect(open.line == rest.line && row.top == still.top)
        #expect(abs(row.height - still.height - 16 * text) < 1e-6)
        #expect(abs(row.closedHeight - still.height) < 1e-6)
        // All in the row keeps its distance from the upper edge.
        #expect([row.name, row.figure, row.note] == [still.name, still.figure, still.note])
        #expect(open.year.top == open.month.bottom)
        let ways = [
            open.others - rest.others, open.calendars - rest.calendars, open.strip - rest.strip,
        ]
        #expect(ways.allSatisfy { abs($0 - 16 * text) < 1e-6 })
    }

    @Test(
        arguments: lengths,
        [
            .attendance(.month), .hours(.week), .others(.month),
            .other(CalendarID("Sport"), .month),
            .settings(nil),
        ] as [Place.Open],
    )
    func `it is not there while something else has the place below the hours`(
        unit: Period.Unit,
        open: Place.Open,
    ) {
        let part = unit == .month ? Pose.Part.monthOpen : .yearOpen
        let pose = Pose.resting(open)
        let poses = [0, 1].map { pose.with(.monthOpen, 0).with(.yearOpen, 0).with(part, $0) }
        #expect(Room.usual.heights(poses[0]) == Room.usual.heights(poses[1]))
        #expect(Room.usual.placeOfCommute(in: unit, poses[1]).opacity == 0)
    }

    @Test(arguments: screens)
    func `the time stands below its hours and clear of what follows`(screen: Screen) {
        let (room, text) = (screen.room, screen.room.text)
        let week = room.placeOfCommute(in: .week, .resting(.hours(.week)))
        #expect(week.opacity == 1)
        #expect(abs(week.foot - room.open(onSite: 1).figure - 20 * text) < 1e-6)
        for unit in Self.lengths {
            let heights = room.heights(.resting(.hours(unit)))
            let row = unit == .month ? heights.month : heights.year
            let place = room.placeOfCommute(in: unit, .resting(.hours(unit)))
            #expect(place.opacity == 1)
            #expect(abs(place.foot - row.top - row.note - 16 * text) < 1e-6)
            // It has as much room above the hairline as the note of the row has at rest.
            let rest = room.rest.month
            #expect(abs(row.bottom - place.foot - rest.height + rest.note) < 1e-6)
        }
    }

    @Test(arguments: lengths, [400.0, 440, 640])
    func `a narrow window on a Mac has the same line`(unit: Period.Unit, width: Double) {
        let (room, pose) = (Room.window(width), Pose.resting(.hours(unit)))
        let (rest, open) = (room.rest.month, room.heights(pose))
        let row = unit == .month ? open.month : open.year
        let place = room.placeOfCommute(in: unit, pose)
        #expect(place.opacity == 1 && abs(place.foot - row.top - rest.note - 16) < 1e-6)
        #expect(abs(row.bottom - place.foot - rest.height + rest.note) < 1e-6)
        #expect(abs(open.strip - room.rest.strip - 16) < 1e-6)
    }

    @Test(arguments: Period.Unit.allCases)
    func `it comes on the last part of the way into its hours`(unit: Period.Unit) {
        let part =
            switch unit {
            case .week: Pose.Part.opening
            case .month: Pose.Part.monthOpen
            case .year: Pose.Part.yearOpen
            }
        let open = Pose.resting(.hours(unit))
        let seen = { (pose: Pose) in Room.usual.placeOfCommute(in: unit, pose).opacity }
        #expect([0, 0.6, 1].map { seen(open.with(part, $0)) } == [0, 0, 1])
        #expect(abs(seen(open.with(part, 0.8)) - 0.5) < 1e-6)
        // It leaves with days on site. A month or a year gives back the line meanwhile, so there it
        // is gone a little sooner.
        let half = seen(open.with(.onSite, 0.5))
        #expect(unit == .week ? half == 0.5 : half > 0.3 && half < 0.4)
        #expect(seen(open.with(.onSite, 0)) == 0)
        // It has gone before the figures are on their way into the settings.
        #expect(seen(open.with(.settings, 0.14)) == 0)
        for other in Period.Unit.allCases where other != unit {
            #expect(Room.usual.placeOfCommute(in: other, open).opacity == 0)
        }
    }
}
