import HoursCore
import Testing

@testable import HoursScreen

/// What the app shows before it knows the calendars.
struct FirstReadingTests {
    @Test
    func `[SR-368881d98c89/AK-z2qb] the week has its name and nothing more`() throws {
        let scenario = Scenario()
        let screen = Screen.on(scenario.today)
        let home = HomePage(screen, at: start, scenario.shown, scenario.unread, .british)
        let week = try #require(home.figures).week
        #expect(week.name.title == "This week")
        #expect(week.hours.actual == .waiting && week.hours.text == nil)
        #expect(week.note == nil && week.onSite?.rate.percent.content == nil)
    }
}
