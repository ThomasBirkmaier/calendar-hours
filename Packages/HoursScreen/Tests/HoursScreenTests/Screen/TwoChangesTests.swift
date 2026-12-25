import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Two changes of the settings, one shortly after the other.
struct TwoChangesTests {
    /// The weeks of March and of May that they change.
    private static let weeks = (first: week(5, 3), second: week(7, 5))

    private var journeys: Journeys
    private var picture: StripPicture

    init() throws {
        journeys = try Journeys()
        picture = Self.picture(journeys.screen, targets: 36, 36)
        journeys.screen.fit(picture, at: start - 8)
    }

    private static func week(_ day: Int, _ month: Int) -> Int {
        Weeks.number(of: Day(day, month, 2_026))
    }

    private static func picture(
        _ screen: Screen,
        targets first: Double,
        _ second: Double,
    ) -> StripPicture {
        let columns = [
            weeks.first: WeekColumn.of([(45, .home)], target: first),
            weeks.second: WeekColumn.of([(45, .home)], target: second),
        ]
        return StripPicture(columns, today: screen.today, formats: .british)
    }

    /// Changes the target from a month on, and lets the reading that follows change both weeks.
    private mutating func change(
        from month: Int,
        at moment: Date,
        targets first: Double,
        _ second: Double,
    ) {
        journeys.change(Journeys.target(20, from: Month(month, of: 2_026)), at: moment)
        let next = Self.picture(journeys.screen, targets: first, second)
        picture = next.replacing(picture, on: journeys.screen.scale(at: moment))
        journeys.screen.fit(picture, at: moment)
    }

    /// Returns the targets of both weeks as they are seen.
    private func targets(at moment: Date) -> (first: Double, second: Double) {
        let columns = picture.columns(on: journeys.screen.scale(at: moment))
        let target = { (week: Int) in columns[week]?.target ?? 0 }
        return (target(Self.weeks.first), target(Self.weeks.second))
    }

    @Test(arguments: [0.05, 0.2, 0.4])
    mutating func `the first one goes on to its end while the second one waits`(after: Double)
        throws
    {
        change(from: 3, at: start, targets: 30, 36)
        let there = try #require(journeys.arrival(after: start))
        let moment = there + after
        let seen = targets(at: moment)
        #expect(seen.first > 30 && seen.first < 36 && seen.second == 36)
        change(from: 5, at: moment, targets: 30, 20)
        let arrival = try #require(journeys.arrival(after: moment))
        #expect(targets(at: moment) == seen)
        let way = stride(from: moment, to: arrival, by: frame).map { targets(at: $0) }
        #expect(zip(way, way.dropFirst()).allSatisfy { $0.first > $1.first || $1.first < 30.05 })
        #expect(way.allSatisfy { $0.second == 36 } && targets(at: there + 0.7).first < 30.05)
        #expect(targets(at: arrival + 0.3).second < 24)
        #expect(targets(at: arrival + 1) == (30, 20))
        #expect(journeys.screen.pose(at: start + 9) == Pose(at: journeys.screen.place, hours: 45))
    }

    @Test
    mutating func `both wait as long as the strip has not come to the first one`() throws {
        change(from: 3, at: start, targets: 30, 36)
        change(from: 5, at: start + 0.2, targets: 30, 20)
        let arrival = try #require(journeys.arrival(after: start + 0.2))
        #expect(targets(at: arrival - 0.001) == (36, 36))
        #expect(targets(at: arrival + 1) == (30, 20))
    }
}
