import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The month that the strip passes on its way to a week that a changed setting changes, and home.
struct VisitMonthTests {
    private var journeys: Journeys

    init() throws { journeys = try Journeys() }

    @Test(arguments: [Place.Open.hours(.week), .hours(.month)])
    mutating func `nothing of a month flashes on the ways there and home`(below open: Place.Open) {
        for step in [Place.Open.settings(nil), open, .settings(nil)] {
            journeys.screen.take(.tap(step), at: start - 5)
        }
        journeys.change()
        let screen = journeys.screen
        let way = stride(from: 0, to: 4, by: frame).map { screen.pose(at: start + $0) }
        #expect(way.allSatisfy { $0.oneMonth == 0 } && way.count { !$0.hasNoMonth } > 40)
        // So does a second change that comes while the strip stands among weeks.
        journeys.change(at: start + 1.2)
        let next = journeys.screen
        let home = stride(from: 1.2, to: 4, by: frame).map { next.pose(at: start + $0) }
        #expect(home.allSatisfy { $0.oneMonth == 0 } && home.count { !$0.hasNoMonth } > 20)
    }

    @Test
    mutating func `a month that is still seen goes evenly on the way to a week`() {
        for step in [Place.Open.settings(nil), .hours(.month)] {
            journeys.screen.take(.tap(step), at: start - 5)
        }
        journeys.screen.take(.tap(.settings(nil)), at: start - 0.1)
        journeys.change()
        let screen = journeys.screen
        let months = stride(from: 0, to: 1, by: frame).map { screen.pose(at: start + $0).oneMonth }
        #expect(months[0] > 0.1 && months.last == 0)
        #expect(zip(months, months.dropFirst()).allSatisfy { abs($0 - $1) < 0.12 })
    }
}
