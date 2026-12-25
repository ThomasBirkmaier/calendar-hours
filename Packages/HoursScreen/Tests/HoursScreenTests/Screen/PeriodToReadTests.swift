import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Around which period the calendars are read while the strip rests or goes somewhere.
struct PeriodToReadTests {
    private let today = Day(14, 10, 2_026)

    private func year(_ screen: Screen, at moment: Date) -> Int {
        screen.periodToRead(at: moment).days.lowerBound.month.year
    }

    @Test
    func `it is the period to which the strip goes, before it is there`() {
        var screen = Screen.on(today)
        #expect(screen.periodToRead(at: start) == Period(.week, containing: today))
        screen.take(.tap(.hours(.month)), at: start)
        screen.take(.move(-24), at: start + 1)
        let month = Period(.month, containing: Day(14, 10, 2_024))
        #expect(screen.periodToRead(at: start + 1) == month)
    }

    @Test
    func `on the way home from the settings it is what is still seen`() {
        var screen = Screen.on(today)
        screen.take(.move(-150), at: start)
        screen.take(.tap(.settings(nil)), at: start + 2)
        screen.take(.tap(.settings(nil)), at: start + 4)
        // The figures already tell of today, and the strip shows the weeks that it leaves.
        #expect(screen.day(at: start + 4) == today)
        #expect(year(screen, at: start + 4) == 2_023)
        #expect(year(screen, at: screen.restsFrom(at: start + 4)) == 2_026)
    }
}
