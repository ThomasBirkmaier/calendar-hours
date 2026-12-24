import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The person goes to another week, month or year with VoiceOver.
struct StripVoiceTests {
    /// Creates a screen on which the week, the month or the year of a day is selected.
    private func screen(_ unit: Period.Unit, around day: Day) -> Screen {
        var screen = Screen.on(day)
        if unit != .week { screen.take(.tap(.hours(unit)), at: start - 9) }
        return screen
    }

    @Test
    func `[SR-c7b9b036cd57/AK-t6d5] one week forward`() {
        var screen = screen(.week, around: Day(13, 1, 2_027))
        #expect(StripValue(screen, .british).value == "This week, 11 to 17 January")
        screen.take(StripValue(screen, .british).next, at: start)
        #expect(StripValue(screen, .british).value == "Week 3, 18 to 24 January")
        let days = screen.period(.week, at: screen.restsFrom).days
        #expect(days == Day(18, 1, 2_027)...Day(24, 1, 2_027))
    }

    @Test
    func `[SR-c7b9b036cd57/AK-dw43] one month back`() {
        var screen = screen(.month, around: Day(13, 1, 2_027))
        screen.take(StripValue(screen, .british).previous, at: start)
        #expect(StripValue(screen, .british).value == "December")
        let days = screen.period(.month, at: screen.restsFrom).days
        #expect(days == Day(1, 12, 2_026)...Day(31, 12, 2_026))
    }

    @Test
    func `[SR-c7b9b036cd57/AK-rx0n] one year forward`() {
        var screen = screen(.year, around: Day(13, 1, 2_027))
        screen.take(StripValue(screen, .british).next, at: start)
        #expect(StripValue(screen, .british).value == "2028")
        let days = screen.period(.year, at: screen.restsFrom).days
        #expect(days == Day(1, 1, 2_028)...Day(31, 12, 2_028))
    }
}
