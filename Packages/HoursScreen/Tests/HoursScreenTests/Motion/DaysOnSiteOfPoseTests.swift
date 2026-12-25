import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// To which figure the days on site belong that a pose shows.
struct DaysOnSiteOfPoseTests {
    private static let units = Period.Unit.allCases
    private static let opens: [Place.Open?] =
        [nil, .remaining, .settings(nil)]
        + units.flatMap { unit in
            [
                .hours(unit), .attendance(unit), .others(unit),
                .other(CalendarID("Training"), unit),
            ]
        }

    /// Returns the length of the period whose days on site are open.
    private func days(_ open: Place.Open?) -> Period.Unit? {
        switch open {
        case .attendance(let unit): unit
        case .remaining: .month
        default: nil
        }
    }

    /// Returns the periods that a pose names on a way of 1.2 s, each one once.
    private func periods(from open: Place.Open?, to goal: Place.Open?) -> [Period.Unit?] {
        var screen = Screen.on()
        for (target, time) in [(open, start), (goal, start + 9)] {
            screen.place = Place(today: screen.today, after: [target].compactMap(\.self))
            screen.settle(at: time)
        }
        return (1...36).map { screen.pose(at: start + 9 + Double($0) / 30).daysOnSite }
            .reduce(into: []) { found, unit in if found.last != .some(unit) { found.append(unit) } }
    }

    @Test(arguments: opens)
    func `at rest they belong to what is open`(open: Place.Open?) {
        #expect(Pose.resting(open).daysOnSite == days(open))
    }

    @Test(arguments: opens)
    func `on every way they are those that were open and then those that will be`(
        open: Place.Open?
    ) {
        for goal in Self.opens {
            // Days that come are there at once, and those that close stay as long as they are seen.
            let ways = [days(open), days(goal)]
            let names = ways[0] == ways[1] || ways[0] == nil ? [ways[1]] : ways
            #expect(periods(from: open, to: goal) == names, "\(goal.debugDescription)")
        }
    }
}
