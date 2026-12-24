import HoursCore
import Testing

@testable import HoursScreen

struct HomePageTests {
    /// Something that is open and a word for what then stands on the screen, or nil for nothing.
    typealias Opened = (open: Place.Open, page: String?)

    private static let training = CalendarID("Training")

    private var scenario = Scenario()

    /// Returns a word for a page that the person has opened.
    private func name(of page: OpenedPage?) -> String? {
        switch page {
        case .attendance: "attendance"
        case .calendar: "calendar"
        case .settings(let page): page.question.map(name) ?? "settings"
        case nil: nil
        }
    }

    private func name(of question: QuestionPage) -> String {
        switch question {
        case .calendars: "calendars"
        case .titles: "titles"
        case .targets: "targets"
        case .goal: "goal"
        }
    }

    @Test(
        arguments: [
            (.hours(.week), nil), (.hours(.month), nil), (.others(.week), nil),
            (.attendance(.week), "attendance"), (.remaining, "attendance"),
            (.other(training, .week), "calendar"),
            (.settings(nil), "settings"), (.settings(.calendars(.work)), "calendars"),
            (.settings(.titles(.commute)), "titles"), (.settings(.targets), "targets"),
            (.settings(.goal), "goal"),
        ] as [Opened]
    )
    func `what is open stands there beside the figures`(opened: Opened) throws {
        #expect(scenario.home(after: []).figures?.opened == nil)
        let page = try #require(scenario.home(after: [.tap(opened.open)]).figures)
        #expect(name(of: page.opened) == opened.page)
        #expect(page.month.name.title == "October")
    }

    @Test
    func `a day stands above what is open, until something else is tapped`() {
        let steps = [Step.tap(.hours(.week)), .day(scenario.today)]
        let page = scenario.home(after: steps).figures
        #expect(page?.shownDay?.name == "Wednesday, 14 October")
        #expect(page?.week.hours.isOpen == true)
        let days = page?.week.days.content?.map(\.isOpen)
        #expect(days == [false, false, true, false, false])
        #expect(scenario.home(after: steps + [.tap(.remaining)]).figures?.shownDay == nil)
    }

    @Test
    func `the rules stand there above a question of the settings, which stays`() {
        let steps = [Step.tap(.settings(.goal))]
        let below = scenario.home(after: steps).figures
        let page = scenario.home(after: steps + [.rules]).figures
        #expect(below?.shownRules == nil && page?.shownRules == RulesPage())
        #expect(page?.opened == below?.opened && page?.opened != nil)
        #expect(scenario.home(after: steps + [.rules, .rules]).figures == below)
    }

    @Test
    func `the strip says what it frames`() {
        #expect(scenario.home(after: []).figures?.strip.name == "Week")
        #expect(scenario.home(after: [.tap(.hours(.year))]).figures?.strip.value == "2026")
    }

    @Test(arguments: [(-1, true), (1, false)])
    func `in another week a button leads back to today`(weeks: Int, isAhead: Bool) throws {
        let start = scenario.home(after: [])
        #expect(start.figures?.today == nil)
        let today = try #require(scenario.home(after: [.move(weeks)]).figures?.today)
        #expect(today.isAhead == isAhead)
        #expect(today.button.text == "Today" && today.button.spoken == "Go to today")
        #expect(scenario.home(after: [.move(weeks), today.button.step]) == start)
    }

    @Test(arguments: [(18, 19, "Week 42", true), (19, 18, "Week 43", false)])
    mutating func `today is the day of the moment, also before the screen knows it`(
        shown: Int,
        now: Int,
        title: String,
        isAhead: Bool,
    ) throws {
        let screen = Screen.on(Day(shown, 10, 2_026))
        scenario.today = Day(now, 10, 2_026)
        let page = try #require(scenario.home(on: screen, at: start).figures)
        #expect(page.week.name.title == title && page.today?.isAhead == isAhead)
        #expect(page.strip.value == page.week.name.spoken)
    }

    @Test
    func `two buttons open and close the rules and the settings`() throws {
        let page = try #require(scenario.home(after: []).figures)
        #expect(page.rules.spoken == "How it counts" && page.rules.step == .rules)
        #expect(page.settings.spoken == "Calendars and rules")
        let open = try #require(scenario.home(after: [.move(1), page.settings.step]).figures)
        #expect(open.settings.text == "Done" && open.settings.spoken == "Done")
        #expect(open.today == nil && open.rules == page.rules)
        #expect(scenario.home(after: [page.settings.step, open.settings.step]).figures == page)
    }
}
