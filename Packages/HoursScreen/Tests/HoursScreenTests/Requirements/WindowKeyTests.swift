import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the keys do on a Mac.
struct WindowKeyTests {
    /// Returns a screen with the hours of a period open around Wednesday, 13 January 2027.
    private func screen(_ unit: Period.Unit) -> Screen {
        var screen = Screen.on(Day(13, 1, 2_027))
        screen.adapt(to: .window(1_120), at: start)
        screen.take(.tap(.hours(unit)), at: start)
        return screen
    }

    @Test(arguments: [(1, 18...24), (-1, 4...10)])
    func `[SR-9537f7d274bb/AK-zvb5] [SR-9537f7d274bb/AK-jwf3] an arrow goes one week in a month`(
        count: Int,
        days: ClosedRange<Int>,
    ) {
        var screen = screen(.month)
        screen.take(.visit(week: Weeks.number(of: screen.place.day) + count), at: start)
        let week = screen.period(.week, at: screen.restsFrom(at: start))
        let (first, last) = (days.lowerBound, days.upperBound)
        #expect(week.days == Day(first, 1, 2_027)...Day(last, 1, 2_027))
        #expect(screen.place.open == .hours(.month))
    }

    @Test
    func `[SR-9537f7d274bb/AK-gtpc] Escape closes the hours of the year`() {
        var screen = screen(.year)
        screen.take(.back, at: start)
        #expect(screen.place.open == nil)
    }
}
