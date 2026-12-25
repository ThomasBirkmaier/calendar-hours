import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The journey to the week that a changed setting changes, while the strip shows another year.
struct VisitYearTests {
    private var journeys: Journeys

    init() throws { journeys = try Journeys() }

    /// Returns what is seen in each millisecond of four seconds.
    private func seen(from moment: Date = start) -> [StripScale] {
        stride(from: 0, through: 4, by: 0.001).map { journeys.screen.scale(at: moment + $0) }
    }

    /// Returns whether the year stays the same between two moments, or whether nobody sees one.
    private func keepsYear(_ last: StripScale, _ next: StripScale) -> Bool {
        abs(next.pose.firstWeek - last.pose.firstWeek) < 1e-3 || max(last.year, next.year) < 1e-3
    }

    @Test(arguments: [-11, -1, 1], [2_026, 2_027])
    mutating func `the strip sets out from that year and comes home to the present one`(
        years: Int,
        goal: Int,
    ) {
        journeys.screen.take(.move(years), at: start - 5)
        let before = journeys.screen
        journeys.change(Journeys.target(20, from: Month(3, of: goal)))
        let screen = journeys.screen
        #expect(
            screen.pose(at: start).withoutFigures == before.pose(at: start).withoutFigures
        )
        #expect(screen.day(at: start) == before.day(at: start))
        let there = Weeks.thursday(of: Weeks.number(of: Day(5, 3, goal)))
        let days = journeys.days(from: start, for: 4)
        #expect(days == [before.day(at: start), there, screen.today])
        #expect(screen.pose(at: start + 9) == Pose(at: screen.place, hours: 45))
    }

    @Test(arguments: [-2, -1, 1])
    mutating func `nobody sees how one year takes the place of the other`(years: Int) {
        journeys.screen.take(.move(years), at: start - 5)
        journeys.change()
        let seen = seen()
        for (last, next) in zip(seen, seen.dropFirst()) {
            #expect(keepsYear(last, next))
            #expect((8...432).contains(next.cursor) && abs(next.cursor - last.cursor) < 5)
        }
    }

    @Test(arguments: [0.05, 0.2, 0.5])
    mutating func `a hand on the way takes the strip over without a jump`(after: Double) {
        journeys.screen.take(.move(-1), at: start - 5)
        journeys.change()
        let touch = start + after
        let seen = journeys.screen.pose(at: touch)
        journeys.screen.scroll(.touched(0), at: touch)
        let held = journeys.screen.pose(at: touch)
        #expect(abs(held.week - seen.week) < 1e-9 && held.firstWeek == seen.firstWeek)
        journeys.screen.scroll(.rested, at: touch)
        let left = self.seen(from: touch)
        for (last, next) in zip(left, left.dropFirst()) {
            #expect(keepsYear(last, next))
        }
        #expect(journeys.screen.pose(at: start + 9) == Pose(at: journeys.screen.place, hours: 45))
    }
}
