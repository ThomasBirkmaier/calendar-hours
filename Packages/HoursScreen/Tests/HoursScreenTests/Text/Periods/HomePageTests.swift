import HoursCore
import Testing

@testable import HoursScreen

struct HomePageTests {
    private var scenario = Scenario()

    @Test(arguments: [(-1, true), (1, false)])
    func `in another week a button leads back to today`(weeks: Int, isAhead: Bool) throws {
        let start = scenario.home(after: [])
        #expect(start.figures?.today == nil)
        let today = try #require(scenario.home(after: [.move(weeks)]).figures?.today)
        #expect(today.isAhead == isAhead)
        #expect(today.button.text == "Today" && today.button.spoken == "Go to today")
        #expect(scenario.home(after: [.move(weeks), today.button.step]) == start)
    }

    @Test
    func `two buttons open and close the rules and the settings`() throws {
        let page = try #require(scenario.home(after: []).figures)
        #expect(page.rules.spoken == "How it counts" && page.rules.step == .tap(.rules))
        #expect(page.settings.spoken == "Calendars and rules")
        let open = try #require(scenario.home(after: [.move(1), page.settings.step]).figures)
        #expect(open.settings.text == "Done" && open.settings.spoken == "Done")
        #expect(open.today == nil && open.rules == page.rules)
        #expect(scenario.home(after: [page.settings.step, open.settings.step]).figures == page)
    }
}
