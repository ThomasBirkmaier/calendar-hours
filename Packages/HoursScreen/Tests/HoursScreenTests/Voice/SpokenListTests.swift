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

    private static func open(_ unit: Period.Unit) -> SpokenHome.Element {
        SpokenHome.Element(TapText("Show all calendars", .step(.tap(.others(unit)))))
    }

    private static func close(_ unit: Period.Unit) -> SpokenHome.Element {
        SpokenHome.Element(TapText("Close the list", .step(.tap(.others(unit)))))
    }

    /// Returns what opens or closes the list, once the person has done some steps.
    private func ways(after steps: Step...) -> [SpokenHome.Element] {
        SpokenHome(scenario.home(after: steps)).elements
            .filter { element in
                if case .step(.tap(.others)) = element.tap { true } else { false }
            }
    }

    @Test
    func `what opens the list stands behind the calendars, and then what closes it`() throws {
        #expect(ways() == [Self.open(.week)])
        #expect(ways(after: .tap(.others(.week))) == [Self.close(.week)])
        let elements = scenario.elements()
        let last = try #require(elements.lastIndex { $0.spoken.hasPrefix("Training, This week") })
        #expect(elements[last + 1] == Self.open(.week))
    }

    @Test
    func `it opens the list of the open month, also from the events of a calendar`() {
        #expect(ways(after: .tap(.hours(.month))) == [Self.open(.month)])
        #expect(ways(after: .tap(.other(CalendarID("Choir"), .month))) == [Self.open(.month)])
        #expect(ways(after: .tap(.hours(.week))).isEmpty)
    }

    @Test
    mutating func `two calendars always have a place, so nothing opens a list`() {
        scenario = Scenario()
        for name in ["Training", "Choir"] {
            scenario.addOther(name, 18..<20, on: scenario.today)
        }
        #expect(ways().isEmpty)
        #expect(ways(after: .tap(.others(.week))) == [Self.close(.week)])
    }

    @Test(arguments: [Period.Unit.week, .month, .year])
    func `the list can be closed in a year without other calendars as well`(unit: Period.Unit)
        throws
    {
        let empty = Step.visit(week: Weeks.number(of: Day(12, 3, 2_025)))
        let list = Step.tap(.others(unit))
        #expect(ways(after: list, empty) == [Self.close(unit)])
        let others = try #require(scenario.others(after: list, empty))
        #expect(others.all.isEmpty && others.lines.isEmpty)
        #expect(others.closing?.text == others.name.title)
        #expect(scenario.others(after: list, empty, list) == nil)
        #expect(ways(after: empty).isEmpty)
    }
}
