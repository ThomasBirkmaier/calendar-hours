import HoursCore
import Testing

@testable import HoursScreen

/// The list in which the person chooses the work or an other calendar.
struct CalendarListTests {
    private static let training = CalendarID("Training")
    private static let month = Step.tap(.hours(.month))

    private var scenario = Scenario()

    /// The week of today with 37.5 hours of work and 6 hours of training.
    init() {
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        scenario.addOther("Training", 14..<20, on: scenario.today)
    }

    @Test
    func `[SR-69286a70adc9/AK-wf5h] a tap on a name in the line opens the list`() throws {
        let line = try #require(scenario.others())
        #expect(line.lines.first?.figures.map(\.name) == ["Training"])
        let page = scenario.home(after: [line.step]).figures
        #expect(page?.others?.isListed == true && page?.opened == nil)
    }

    @Test
    func `[SR-69286a70adc9/AK-hkzb] the list names the work first`() {
        let list = scenario.others(after: .tap(.others(.week)))?.listed
        #expect(list?.map(\.name) == ["Work", "Training"])
        #expect(list?.map(\.hours) == [.known("37.5"), .known("6")])
        #expect(list?.allSatisfy { !$0.isMarked } == true)
    }

    @Test
    func `[SR-69286a70adc9/AK-hv2k] the list marks the calendar that was open`() {
        let open = Step.tap(.other(Self.training, .month))
        let step = scenario.others(after: open)?.step
        let list = scenario.others(after: open, step)
        #expect(list?.isListed == true && list?.name.title == "October")
        #expect(list?.listed.filter(\.isMarked).map(\.name) == ["Training"])
        #expect(list?.opened == nil)
    }

    @Test
    func `[SR-69286a70adc9/AK-b299] a calendar in the list opens its titles`() throws {
        let list = Step.tap(.others(.year))
        let first = try #require(scenario.others(after: list)?.all.first)
        #expect(first.step == .tap(.other(Self.training, .year)))
        #expect(scenario.titles(after: list, first.step).map(\.first) == ["Event"])
    }

    @Test
    mutating func `[SR-69286a70adc9/AK-p2vj] alone, the work opens its titles at once`() throws {
        scenario.removeCalendar("Training")
        let line = try #require(scenario.others(after: Self.month))
        #expect(line.all.isEmpty && line.work?.name == "Work")
        let page = scenario.home(after: [Self.month, line.step]).figures
        #expect(page?.others?.opened?.id == .work && page?.others?.name.title == "October")
        #expect(scenario.titles(after: Self.month, .tap(.work(.month))).isEmpty == false)
        // The same tap closes them again, because there is no list to go to.
        let step = try #require(page?.others?.step)
        #expect(scenario.home(after: [Self.month, line.step, step]).figures?.opened == nil)
    }

    @Test
    mutating func `[SR-69286a70adc9/AK-d6gj] a missing work calendar is not in the list`() {
        scenario.removeCalendar(Scenario.work)
        let list = scenario.others(after: .tap(.others(.week)))
        #expect(list?.isListed == true && list?.listed.map(\.name) == ["Training"])
    }

    @Test
    func `a page counts what it leaves out, also the work`() {
        let others = scenario.others(after: .tap(.others(.week)))
        #expect([0, 1, 2].map { others?.rest(ofPageWith: $0) } == ["+2", "+1", nil])
    }
}
