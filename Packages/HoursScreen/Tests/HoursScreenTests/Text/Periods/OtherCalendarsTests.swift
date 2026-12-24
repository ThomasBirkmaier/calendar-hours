import HoursCore
import Testing

@testable import HoursScreen

struct OtherCalendarsTests {
    private var scenario = Scenario()
    private let training = CalendarID("Training")

    init() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
    }

    @Test(
        arguments: [
            (nil, .week), (.remaining, .week), (.rules, .week), (.hours(.month), .month),
            (.others(.month), .month), (.other(CalendarID("Training"), .year), .year),
        ] as [(Place.Open?, Period.Unit)]
    )
    func `the hours are those of the period that is on show`(
        open: Place.Open?,
        unit: Period.Unit,
    ) throws {
        let steps = open.map { [Step.tap($0)] } ?? []
        let others = try #require(scenario.home(after: steps).figures?.others)
        let names = [Period.Unit.week: "This week", .month: "October", .year: "2026"]
        #expect(others.name.title == names[unit])
        #expect(others.all.map(\.step) == [.tap(.other(training, unit))])
    }

    @Test
    func `the settings take their place`() {
        #expect(scenario.others(after: .tap(.settings(nil))) == nil)
    }

    @Test
    func `an open calendar stays on show in a year without its events`() throws {
        let open = Step.tap(.other(training, .week))
        let next = Step.visit(week: Weeks.number(of: Day(14, 10, 2_027)))
        #expect(scenario.others(after: next) == nil)
        let others = try #require(scenario.others(after: open, next))
        #expect(others.all.map(\.name) == ["Training"] && others.all.map(\.hours) == [.nothing])
    }

    @Test
    func `before the first reading no calendar is named`() {
        let screen = Screen.on(scenario.today)
        let page = HomePage(screen, at: start, Facts(nil, at: scenario.moment), .british)
        #expect(page.figures != nil && page.figures?.others == nil)
    }
}
