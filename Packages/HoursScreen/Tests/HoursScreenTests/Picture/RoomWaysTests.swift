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
        nil, .hours(.week), .attendance(.week), .other(CalendarID("Training"), .week),
        .settings(nil),
    ]
    private static let ways = places.flatMap { start in
        places.map { Way(start: start, goal: $0) }
    }
    private static let sizes = [
        Size(width: 375, height: 647), Size(width: 402, height: 778),
        Size(width: 440, height: 860),
    ]

    /// Returns the poses of a way in steps of 10 ms, as the springs have them.
    private func poses(_ way: Way) -> [Pose] {
        var screen = Screen.on(Day(14, 10, 2_026))
        for (open, time) in [(way.start, start), (way.goal, start + 10)] {
            screen.place = Place(today: screen.today, countsDaysOnSite: true)
            if let open { screen.place.tap(open) }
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
                #expect(middles.allSatisfy { $0 + opening.block / 2 <= room.heights(pose).month })
            }
        }
    }

    @Test(arguments: ways)
    func `rows that are narrow at both ends stay narrow`(way: Way) {
        let isNarrow = { [Self.places[1], Self.places[3]].contains($0) }
        let room = Room(size: Self.sizes[1])
        for pose in poses(way) {
            let heights = room.heights(pose)
            #expect(heights.others <= heights.strip + 1e-6)
            #expect(heights.others < heights.calendars)
            #expect(room.eventGrid(pose, in: .week).space.height >= 0)
            guard isNarrow(way.start), isNarrow(way.goal) else { continue }
            // The week is a little slower than the events, so the rows breathe by a point.
            #expect(heights.row < room.open.row + 3)
        }
    }
}
