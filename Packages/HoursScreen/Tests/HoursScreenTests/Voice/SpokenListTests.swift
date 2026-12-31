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

    /// Returns the line, or what it has opened, from the first of its elements on, once the person
    /// has done some steps and the line has room for one calendar.
    private func elements(after steps: Step...) -> [SpokenHome.Element] {
        let page = scenario.home(after: steps)
        return SpokenHome(page, showing: page.figures?.others?.lines.last).calendars
    }

    @Test
    func `the line is one button, which says all that stands in it`() {
        let line = elements()
        #expect(
            line.map(\.spoken) == ["This week, 12 to 18 October: Choir 2 hours, 2 more calendars"]
        )
        #expect(line.first?.tap == .step(.tap(.others(.week))) && line.first?.disclosure == .closed)
    }

    @Test
    func `the open list has the work, all calendars and then the way out`() {
        let list = elements(after: .tap(.others(.week)))
        let week = "This week, 12 to 18 October"
        #expect(
            list.map(\.spoken) == [
                "Work, \(week): 0 hours", "Choir, \(week): 2 hours", "Study, \(week): 2 hours",
                "Training, \(week): 2 hours", "Close the list",
            ]
        )
        #expect(list.last?.tap == .step(.close))
        #expect(list.dropLast().allSatisfy { $0.disclosure == .closed })
    }

    @Test
    func `an open calendar is the line, which leads back to the list of the same month`() {
        let choir = Step.tap(.other(CalendarID("Choir"), .month))
        let line = elements(after: choir)
        #expect(line.first?.spoken == "Choir, October: 2 hours")
        #expect(line.first?.tap == .step(.tap(.others(.month))) && line.first?.disclosure == .open)
        #expect(line.contains { $0.spoken == "Close the titles" && $0.tap == .step(.close) })
        #expect(elements(after: .tap(.hours(.week))).allSatisfy { $0.tap != .step(.close) })
    }

    @Test(arguments: [(Period.Unit.week, "Week 11"), (.month, "March"), (.year, "2025")])
    func `the list can be closed in a year without other calendars as well`(
        unit: Period.Unit,
        name: String,
    ) throws {
        let empty = Step.visit(week: Weeks.number(of: Day(12, 3, 2_025)))
        let list = Step.tap(.others(unit))
        let others = try #require(scenario.others(after: list, empty))
        #expect(others.all.isEmpty && others.lines.isEmpty && others.page { _ in true } == nil)
        #expect(others.closing?.text == name && others.closing?.spoken == "Close the list")
        #expect(others.listed.map(\.id) == [.work])
        #expect(scenario.others(after: list, empty, .close) == nil)
    }
}
