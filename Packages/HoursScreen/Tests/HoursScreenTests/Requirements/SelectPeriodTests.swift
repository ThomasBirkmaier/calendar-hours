import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The person selects a week, a month or a year.
struct SelectPeriodTests {
    /// Creates a screen on which the period around a day is selected.
    private func screen(_ unit: Period.Unit, around day: Day, today: Day? = nil) -> Screen {
        var screen = Screen.on(today ?? day)
        if unit != .week { screen.take(.tap(.hours(unit)), at: start - 9) }
        screen.take(.visit(week: Weeks.number(of: day)), at: start - 9)
        return screen
    }

    /// Returns the names of the period on show and of its year, once everything rests.
    private func names(_ screen: Screen) -> [String] {
        screen.names([screen.place.unit, .year], at: screen.restsFrom(at: start))
    }

    /// Returns the days of the period on show, once everything rests.
    private func days(_ screen: Screen) -> ClosedRange<Day> {
        screen.period(screen.place.unit, at: screen.restsFrom(at: start)).days
    }

    @Test
    func `[SR-52ce13288a6a/AK-yrs6] one week back`() {
        var screen = screen(.week, around: Day(13, 1, 2_027))
        screen.take(.move(-1), at: start)
        #expect(days(screen) == Day(4, 1, 2_027)...Day(10, 1, 2_027))
        #expect(names(screen) == ["Week 1", "4 – 10 Jan", "2027"])
    }

    @Test
    func `[SR-52ce13288a6a/AK-cmkw] one week forward into another year`() {
        var screen = screen(.week, around: Day(30, 12, 2_026))
        screen.take(.move(1), at: start)
        #expect(days(screen) == Day(4, 1, 2_027)...Day(10, 1, 2_027))
        #expect(names(screen) == ["Week 1", "4 – 10 Jan", "2027"])
    }

    @Test
    func `[SR-52ce13288a6a/AK-rzpk] one month back into another year`() {
        var screen = screen(.month, around: Day(13, 1, 2_027))
        screen.take(.move(-1), at: start)
        #expect(days(screen) == Day(1, 12, 2_026)...Day(31, 12, 2_026))
        #expect(names(screen) == ["December", "2026"])
    }

    @Test
    func `[SR-52ce13288a6a/AK-cryj] one year forward`() {
        var screen = screen(.year, around: Day(13, 1, 2_027))
        screen.take(.move(1), at: start)
        #expect(days(screen) == Day(1, 1, 2_028)...Day(31, 12, 2_028))
        #expect(names(screen) == ["2028", "2028"])
    }

    @Test
    func `[SR-52ce13288a6a/AK-sygp] back to today`() {
        var screen = screen(.week, around: Day(12, 3, 2_025), today: Day(13, 1, 2_027))
        #expect(days(screen) == Day(10, 3, 2_025)...Day(16, 3, 2_025))
        #expect(names(screen) == ["Week 11", "10 – 16 Mar", "2025"])
        screen.take(.today, at: start)
        #expect(days(screen) == Day(11, 1, 2_027)...Day(17, 1, 2_027))
        #expect(names(screen) == ["This week", "11 – 17 Jan", "2027"])
    }
}
