import HoursCore
import Testing

@testable import HoursScreen

/// The titles behind the actual hours of a week, a month or a year.
struct TitlesOfWorkTests {
    private static let work = Step.tap(.work(.month))

    private let monday = Day(11, 1, 2_027)
    private var scenario = Scenario()

    init() { scenario.today = Day(13, 1, 2_027) }

    /// Returns what leads to them, once the person has done some steps.
    private func entry(after steps: Step...) -> OtherCalendarFigure? {
        scenario.home(after: steps).figures?.others?.work
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-k313] a title counts once in all work calendars`() {
        scenario.assign(.work, to: "Second office")
        scenario.calendars.append("Second office")
        scenario.add("Project North", on: monday, at(8)..<at(12))
        scenario.add("project north", on: monday, at(10)..<at(13), in: "Second office")
        let shown = scenario.titles(after: .tap(.hours(.month)), Self.work)
        #expect(shown == [["Project North", "5"]])
        #expect(scenario.titles(after: .tap(.hours(.year)), .tap(.work(.year))) == shown)
    }

    @Test
    mutating func `a year has the titles of all its months`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Focus", on: Day(9, 2, 2_027), at(8)..<at(10))
        scenario.add("Review", on: Day(4, 5, 2_027), at(9)..<at(10))
        #expect(scenario.titles(after: Self.work) == [["Focus", "4"]])
        let year = scenario.titles(after: .tap(.work(.year)))
        #expect(year == [["Focus", "6"], ["Review", "Tue 4 May", "1"]])
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-rj2j] a commute is no title of work`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Focus", on: monday, at(14)..<at(16))
        scenario.add("Train", on: monday, at(7, 15)..<at(8), in: Scenario.commute)
        #expect(scenario.titles(after: .tap(.hours(.month)), Self.work) == [["Focus", "6"]])
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-fy2k] a work calendar that goes missing takes them away`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        #expect(entry(after: Self.work)?.isOpen == true)
        scenario.removeCalendar(Scenario.work)
        let page = scenario.home(after: [Self.work]).figures
        #expect(page?.others == nil && page?.opened == nil)
        #expect(page?.month.name.title == "January" && page?.month.hours.isOpen == true)
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-n9sm] a missing commute calendar leaves them`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.removeCalendar(Scenario.commute)
        #expect(scenario.facts.cause != nil && entry(after: .tap(.hours(.month))) != nil)
        #expect(scenario.titles(after: .tap(.hours(.month)), Self.work) == [["Focus", "4"]])
    }

    @Test
    func `[SR-f27c6a7804ae/AK-h8rq] a month without work says that there are no events`() {
        let page = scenario.titlePage(after: [.tap(.hours(.month)), .move(1), Self.work])
        #expect(page?.titles == .known([]) && page?.noEvents == "No events")
        #expect(page?.name == .known("Work"))
        #expect(entry(after: .tap(.hours(.month)), .move(1))?.isOpen == false)
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-j10t] the list leads to those of a week`() throws {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        scenario.add("Focus", on: monday, at(8)..<at(12))
        let list = Step.tap(.others(.week))
        #expect(scenario.others(after: nil)?.step == list)
        let step = try #require(entry(after: list)?.step)
        #expect(scenario.titles(after: list, step) == [["Focus", "4"]])
    }

    @Test
    func `[SR-f27c6a7804ae/AK-fgm8] they need no other calendar`() throws {
        let page = scenario.home(after: [.tap(.hours(.month)), .move(1)]).figures
        let others = try #require(page?.others)
        #expect(others.work?.name == "Work" && others.step == Self.work)
        #expect(others.all.isEmpty && others.lines.isEmpty && others.name.title == "February")
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-nydk] the number of the others leaves them out`() {
        scenario.today = Day(10, 2, 2_027)
        for name in ["Training", "Choir", "Study", "Family", "Errands"] {
            scenario.addOther(name, 18..<20, on: scenario.today)
        }
        let others = scenario.others(after: .tap(.hours(.month)))
        #expect(others?.work != nil && others?.all.count == 5)
        let line = others?.lines.first { $0.figures.count == 2 }
        #expect(line?.rest?.text == "+3" && line?.rest?.spoken == "3 more calendars")
        #expect(others?.page { _ in true }?.rest == nil)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-wty5] a missing work calendar offers no titles of work`() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        #expect(entry(after: .tap(.hours(.month))) != nil)
        scenario.removeCalendar(Scenario.work)
        let page = scenario.home(after: [.tap(.hours(.month))]).figures
        #expect(page?.others?.all.count == 1 && page?.others?.work == nil)
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-nbvb] a title of work opens its events`() {
        scenario.today = Day(10, 2, 2_027)
        scenario.add("Focus", on: Day(2, 2, 2_027), at(8)..<at(12))
        scenario.add("Review", on: Day(4, 2, 2_027), at(9)..<at(10))
        #expect(scenario.eventsOfTitle(after: .tap(.hours(.month)), Self.work).isEmpty)
        let focus = Step.title(EventTitle("Focus"))
        let events = scenario.eventsOfTitle(after: .tap(.hours(.month)), Self.work, focus)
        #expect(events == [["Tue 2", "08:00 – 12:00"]])
    }
}
