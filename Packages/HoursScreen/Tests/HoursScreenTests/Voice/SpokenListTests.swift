import HoursCore
import Testing

@testable import HoursScreen

/// How VoiceOver comes into the list of all other calendars and out of it.
struct SpokenListTests {
    private var scenario = Scenario()

    init() {
        for name in ["Training", "Choir", "Study"] {
            scenario.addOther(name, 18..<20, on: scenario.today)
        }
    }

    /// Returns what opens or closes the list, once the person has done some steps
    /// and the line has room for one calendar.
    private func ways(after steps: Step...) -> [SpokenHome.Element] {
        let page = scenario.home(after: steps)
        return SpokenHome(page, showing: page.figures?.others?.lines.last).elements
            .filter { element in
                if case .step(.tap(.others)) = element.tap { true } else { false }
            }
    }

    private func way(_ words: String, _ unit: Period.Unit) -> SpokenHome.Element {
        SpokenHome.Element(TapText(words, .step(.tap(.others(unit)))))
    }

    @Test
    func `the way into the list stands behind the calendars, and in its place the way out`() throws
    {
        #expect(ways() == [way("2 more calendars", .week)])
        #expect(ways(after: .tap(.others(.week))) == [way("Close the list", .week)])
        let page = scenario.home(after: [])
        let line = page.figures?.others?.lines.last
        let spoken = SpokenHome(page, showing: line).elements.map(\.spoken)
        let last = try #require(spoken.lastIndex { $0.hasPrefix("Training, This week") })
        #expect(spoken[last + 1] == "2 more calendars")
    }

    @Test
    func `it leads to the list of the open month, also from the events of a calendar`() {
        let choir = Step.tap(.other(CalendarID("Choir"), .month))
        #expect(ways(after: .tap(.hours(.month))) == [way("2 more calendars", .month)])
        #expect(ways(after: choir) == [way("2 more calendars", .month)])
        #expect(ways(after: .tap(.hours(.week))).isEmpty)
    }

    @Test(arguments: [(Period.Unit.week, "Week 11"), (.month, "March"), (.year, "2025")])
    func `the list can be closed in a year without other calendars as well`(
        unit: Period.Unit,
        name: String,
    ) throws {
        let empty = Step.visit(week: Weeks.number(of: Day(12, 3, 2_025)))
        let list = Step.tap(.others(unit))
        #expect(ways(after: list, empty) == [way("Close the list", unit)])
        let others = try #require(scenario.others(after: list, empty))
        #expect(others.all.isEmpty && others.lines.isEmpty && others.page { _ in true } == nil)
        #expect(others.closing?.text == name)
        // Then only the word for the work stands beside an open month or year.
        #expect(scenario.others(after: list, empty, list)?.all.isEmpty != false)
        #expect(ways(after: list, empty, list).isEmpty)
        #expect(ways(after: empty).isEmpty)
    }
}
