import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// To which figure the days on site belong that a pose shows.
struct DaysOnSiteOfPoseTests {
    private static let units = Period.Unit.allCases

    /// Returns the periods that a pose names on a way of 1.2 s, each one once.
    private func periods(
        from open: Place.Open?,
        to goal: Place.Open?,
    ) -> [Period.Unit?] {
        var screen = Screen.on()
        for (target, time) in [(open, start), (goal, start + 9)] {
            screen.place = Place(today: screen.today, after: [target].compactMap(\.self))
            screen.settle(at: time)
        }
        return (1...72).map { screen.pose(at: start + 9 + Double($0) / 60).daysOnSite }
            .reduce(into: []) { found, unit in if found.last != .some(unit) { found.append(unit) } }
    }

    @Test(arguments: units)
    func `at rest they belong to what is open`(unit: Period.Unit) {
        #expect(Pose.resting(.attendance(unit)).daysOnSite == unit)
        #expect(Pose.resting(.hours(unit)).daysOnSite == nil)
        #expect(Pose.resting().daysOnSite == nil)
        #expect(Pose.resting(.remaining).daysOnSite == .month)
    }

    @Test(arguments: units)
    func `days that close stay those of their period to the end`(unit: Period.Unit) {
        for goal in [nil, .hours(unit), .settings(nil)] as [Place.Open?] {
            #expect(Set(periods(from: .attendance(unit), to: goal)) == [unit, nil])
        }
        #expect(Set(periods(from: nil, to: .attendance(unit))) == [unit])
    }

    @Test(arguments: units, units)
    func `on the way from one to another they change hands once`(
        unit: Period.Unit,
        goal: Period.Unit,
    ) {
        let seen = periods(from: .attendance(unit), to: .attendance(goal))
        #expect(seen == (unit == goal ? [unit] : [unit, goal]))
    }
}
