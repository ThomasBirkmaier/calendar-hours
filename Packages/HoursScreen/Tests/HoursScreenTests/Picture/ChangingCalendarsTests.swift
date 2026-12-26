import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The hours of one calendar that go from what was known of them to what is known now.
struct ChangingCalendarsTests {
    private static let training = CalendarID("Training")
    private static let day = Day(17, 10, 2_026)
    private static let week = Weeks.number(of: day)

    /// Returns the picture with one event of some hours in the present week, or with none.
    private func picture(_ hours: Int) -> StripPicture {
        var scenario = Scenario()
        scenario.calendars.append("Training")
        if hours > 0 {
            scenario.add("Ride", on: Self.day, at(8)..<at(8 + hours), in: "Training")
        }
        return scenario.picture
    }

    /// Returns a scale in the middle of a change, on which 12 hours are the longest week.
    private func scale(_ renewal: Double, after last: Double = 1) -> StripScale {
        let open = Pose.resting(.other(Self.training, .week), on: Self.day)
        let pose = open.with(.calendarHours, 12).with(.renewal, renewal).with(.lastRenewal, last)
        return StripScale(pose, telling: Self.day)
    }

    /// Returns how high the block of the week is.
    private func height(_ picture: StripPicture, on scale: StripScale) -> Double {
        let blocks = picture.weeks(Self.week...Self.week, on: scale, isOnGlass: true, isBent: true)
            .compactMap(\.block)
        #expect(blocks.count <= 1)
        return blocks.first?.height ?? 0
    }

    @Test(arguments: [(4, 8), (8, 4), (0, 6), (6, 0)])
    func `a block goes evenly to its new height, and the hairline of the cursor with it`(
        before: Int,
        after: Int,
    ) {
        let change = picture(after).replacing(picture(before), on: scale(1))
        let hour = (scale(1).frame.height - 14) / 1.45 / 12
        for part in [0.0, 0.25, 0.5, 1] {
            let hours = Double(before).mixed(with: Double(after), part)
            #expect(abs(height(change, on: scale(part)) - hours * hour) < 1e-6)
            let ends = change.runner(on: scale(part)).cursor.compactMap { $0.line.last?.top }
            #expect(abs(scale(part).base - (ends.max() ?? 0) - hours * hour - 3) < 0.4)
        }
    }

    @Test
    func `a second change waits while the first one goes on to its end`() {
        let first = picture(8).replacing(picture(4), on: scale(1))
        let second = picture(2).replacing(first, on: scale(0.5))
        let hour = height(picture(1), on: scale(1))
        for (part, last, hours) in [(0, 0.5, 6), (0, 1, 8), (0.5, 1, 5), (1, 1, 2.0)] {
            #expect(abs(height(second, on: scale(part, after: last)) - hours * hour) < 1e-6)
        }
        // Without any change there is nothing to go to.
        #expect(!first.replacing(first, on: scale(1)).changes && first.changes)
    }

    @Test
    func `the blocks set out with a reading that changes nothing but the calendar`() {
        var screen = Screen.on()
        screen.fit(picture(4), at: start - 9)
        screen.take(.tap(.other(Self.training, .week)), at: start - 9)
        let next = picture(8).replacing(picture(4), on: screen.scale(at: start))
        screen.fit(next, at: start)
        #expect(next.past.isEmpty && screen.pose(at: start).renewal == 0)
        let heights = (0...120)
            .map { height(next, on: screen.scale(at: start + Double($0) * frame)) }
        #expect(zip(heights, heights.dropFirst()).allSatisfy { abs($0 - $1) < 6 })
    }
}
