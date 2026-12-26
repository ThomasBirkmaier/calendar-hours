import HoursCore
import Testing

@testable import HoursScreen

/// Which calendars the app shows and which ones it offers once the user leaves some out.
struct LeaveOutTests {
    private static let settings = Step.tap(.settings(nil))
    private static let choice = Step.tap(.settings(.others))

    private var scenario = Scenario()

    init() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        scenario.addOther("Garden", 15..<17, on: scenario.today)
    }

    /// Returns the calendars that the opened question offers.
    private func offered(after steps: Step...) throws -> [String] {
        let question = try #require(scenario.home(after: steps).settings?.question)
        guard case .calendars(let page) = question else { return [] }
        return page.choices.content?.map(\.name) ?? []
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-wz0d] a calendar that is left out is not named`() throws {
        try scenario.tapOthers("Garden")
        let all = scenario.others()?.all
        #expect(all?.map(\.name) == ["Training"] && all?.map(\.hours) == [.known("2")])
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-s891] it is not among those that are counted`() throws {
        for calendar in ["Choir", "Study", "Errands"] {
            scenario.addOther(calendar, 18..<19, on: scenario.today)
        }
        let line = { (scenario: Scenario) in
            scenario.others()?.lines.first { $0.figures.count == 2 }
        }
        #expect(line(scenario)?.rest?.text == "+3")
        try scenario.tapOthers("Garden", "Choir")
        #expect(line(scenario)?.figures.map(\.name) == ["Training", "Errands"])
        #expect(line(scenario)?.rest?.text == "+1")
    }

    @Test(arguments: [nil, .tap(.hours(.month)), .tap(.hours(.year))] as [Step?])
    mutating func `[SR-48a4cedc4c57/AK-yzmh] without any, no list is left`(step: Step?) throws {
        try scenario.tapOthers("Garden", "Training")
        let others = scenario.others(after: step)
        // The word that opens the titles of the work stands in a month and a year without any.
        #expect(others?.all.isEmpty != false && (others == nil) == (step == nil))
        scenario.removeCalendar("Garden")
        scenario.removeCalendar("Training")
        #expect(scenario.others(after: step) == others)
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-bgr9] a calendar with only full days is not offered`() throws
    {
        scenario.calendars.append("Birthdays")
        scenario.addAllDay("Birthday", on: scenario.today...scenario.today, in: "Birthdays")
        #expect(try offered(after: Self.settings, Self.choice) == ["Garden", "Training"])
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-srpr] one that was used last year is offered`() throws {
        scenario.addOther("Choir", 18..<19, on: Day(12, 3, 2_025))
        let all = try offered(after: Self.settings, Self.choice)
        #expect(all == ["Garden", "Training", "Choir"])
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-yxh7] its open titles go with a delivered choice`() {
        var window = scenario.window(after: [.tap(.other(CalendarID("Garden"), .month))])
        let isNamed = { (screen: Screen, scenario: Scenario) in
            let time = screen.restsFrom(at: start)
            let figures = scenario.home(on: screen, at: time).figures
            return figures.map { texts(in: $0).contains { $0.contains("Garden") } }
        }
        #expect(isNamed(window, scenario) == true)
        scenario.leaveOut("Garden")
        window.follow(scenario.facts, at: start)
        #expect(isNamed(window, scenario) == false && window.place.open == .hours(.month))
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-tp5y] a single calendar is not asked for`() throws {
        scenario.removeCalendar("Training")
        let page = try #require(scenario.home(after: [Self.settings]).settings)
        #expect(!page.sentences.contains { $0.id == .others })
    }

    @Test
    mutating func `[SR-48a4cedc4c57/AK-v8h9] the first start shows all and does not ask`() throws {
        scenario.settings = SettingsDocument()
        #expect(scenario.others()?.all.map(\.name) == ["Garden", "Training"])
        let page = try #require(scenario.home(after: [Self.settings]).settings)
        #expect(page.introduction != nil && !page.sentences.contains { $0.id == .others })
        let open = scenario.home(after: [Self.settings, Self.choice]).settings
        #expect(open?.introduction != nil && open?.question == nil)
    }

    @Test
    mutating func `[SR-93d00e07a1fa/AK-t47r] the menu does not offer it`() throws {
        #expect(scenario.figures()?.allOthers.map(\.name) == ["Garden", "Training"])
        try scenario.tapOthers("Garden")
        #expect(scenario.figures()?.allOthers.map(\.name) == ["Training"])
    }
}
