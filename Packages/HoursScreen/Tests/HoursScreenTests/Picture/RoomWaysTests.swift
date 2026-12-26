import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The heights on the way from anything that is open to anything else.
struct RoomWaysTests {
    /// A way from one place to another one.
    struct Way: CustomTestStringConvertible {
        let start: Place.Open?
        let goal: Place.Open?
        var testDescription: String { "\(start.debugDescription) to \(goal.debugDescription)" }
    }

    private static let places: [Place.Open?] = [
        nil, .hours(.week), .attendance(.week), .others(.week),
        .other(CalendarID("Training"), .week), .settings(nil),
    ]
    private static let ways = ways(from: places, to: places)
    /// The ways between two places without a line for the time with the commute, although the hours
    /// of a month or a year open or close behind them.
    ///
    /// The calendars of a month or a year only open while its hours are open or one of them is.
    private static let waysWithoutLine: [Way] = {
        let training = CalendarID("Training")
        let figures: [Place.Open?] =
            [nil, .remaining, .attendance(.week), .attendance(.month), .attendance(.year)]
        let week: [Place.Open?] = [.others(.week), .other(training, .week)]
        let month: [Place.Open?] = [.others(.month), .other(training, .month)]
        let year: [Place.Open?] = [.others(.year), .other(training, .year)]
        return ways(from: figures + week + month + year, to: figures + week)
            + ways(from: month, to: month) + ways(from: year, to: year)
    }()
    private static let sizes = [
        Size(width: 375, height: 647), Size(width: 402, height: 778),
        Size(width: 440, height: 860),
    ]

    private static func ways(from starts: [Place.Open?], to goals: [Place.Open?]) -> [Way] {
        starts.flatMap { start in goals.map { Way(start: start, goal: $0) } }
    }

    /// Returns the poses of a way in steps of 10 ms, as the springs have them.
    private func poses(_ way: Way) -> [Pose] {
        var screen = Screen.on(Day(14, 10, 2_026))
        for (open, time) in [(way.start, start), (way.goal, start + 10)] {
            screen.place = Place(today: screen.today, countsDaysOnSite: true)
            if let open { screen.place.tap(open, today: screen.today) }
            screen.settle(at: time)
        }
        return stride(from: 10.0, through: 11.5, by: 0.01).map { screen.pose(at: start + $0) }
    }

    @Test(arguments: ways)
    func `no day of the week ever reaches the row of the month`(way: Way) {
        for (size, days) in zip(Self.sizes, 5...7) {
            let room = Room(size: size)
            let opening = room.opening(.rows(days))
            for pose in poses(way) {
                let middles = (0..<days)
                    .map { opening.position(of: $0, after: pose.opening).level }
                #expect(
                    middles.allSatisfy { $0 + opening.block / 2 <= room.heights(pose).month.top }
                )
            }
        }
    }

    @Test(arguments: ways)
    func `rows that are narrow at both ends stay narrow`(way: Way) {
        let narrow = [Self.places[1], Self.places[3], Self.places[4]]
        let room = Room(size: Self.sizes[1])
        for pose in poses(way) {
            let heights = room.heights(pose)
            #expect(heights.others <= heights.strip + 1e-6)
            #expect(heights.others < heights.calendars)
            #expect(room.eventGrid(pose, in: .week).space.height >= 0)
            guard narrow.contains(way.start), narrow.contains(way.goal) else { continue }
            // The week is a little slower than the list and the events, so with it the rows
            // breathe by a point. Between those two they stay as they are.
            let isAlike = ![way.start, way.goal].contains(.hours(.week))
            let open = room.open(onSite: 1).month.height
            #expect(heights.month.height < open + (isAlike ? 0.1 : 3))
        }
    }

    @Test(arguments: waysWithoutLine)
    func `hours that open or close behind something else move no row on the way`(way: Way) {
        let room = Room(size: Self.sizes[1])
        for pose in poses(way) {
            let (seen, still) =
                (room.heights(pose), room.heights(pose.with(.monthOpen, 0).with(.yearOpen, 0)))
            #expect(abs(seen.year.top - still.year.top) < 0.1)
            #expect(abs(seen.strip - still.strip) < 0.1)
        }
    }
}
