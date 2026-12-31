import HoursCore
import Testing

@testable import HoursScreen

/// Which of the other calendars stand on the home screen, and in which order.
struct OtherCalendarsLineTests {
    private var scenario = Scenario()

    init() {
        // The one with the most hours in the year has its hours after this week.
        for (index, title) in ["Garden", "Choir", "Study", "Training", "Errands"].enumerated() {
            scenario.addOther(title, 8..<(9 + index), on: scenario.today)
            scenario.addOther(title, 8..<(18 - index), on: Day(24, 11, 2_026))
            scenario.addOther(title, 8..<(18 - index), on: Day(25, 11, 2_026))
        }
    }

    /// Returns the line for a number of calendars that fit, once the person has done some steps.
    private func line(of count: Int, after steps: Step...) -> OtherCalendars.Line? {
        let others = scenario.home(after: steps).figures?.others
        return others?.lines.first { $0.figures.count == count }
    }

    private func week(_ calendar: String) -> Step { .tap(.other(CalendarID(calendar), .week)) }

    @Test
    func `[SR-a12787a3bdfc/AK-fnyb] the most hours in the year stand first`() {
        let all = scenario.others()?.all ?? []
        #expect(all.map(\.name) == ["Garden", "Choir", "Study", "Training", "Errands"])
        #expect(all.map(\.hours) == (1...5).map { .known("\($0)") })
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-yt6k] the same hours stand in the order of the alphabet`() {
        scenario = Scenario()
        for title in ["Training", "Household"] {
            scenario.addOther(title, 8..<9, on: scenario.today)
        }
        #expect(scenario.others()?.all.map(\.name) == ["Household", "Training"])
    }

    @Test
    func `[SR-a12787a3bdfc/AK-gzdt] where two fit the others are counted`() {
        let line = line(of: 2)
        #expect(line?.figures.map(\.name) == ["Garden", "Choir"])
        #expect(line?.figures.map(\.hours) == [.known("1"), .known("2")])
        #expect(line?.rest?.text == "+3" && line?.rest?.spoken == "3 more calendars")
        #expect(self.line(of: 4)?.rest?.spoken == "1 more calendar")
    }

    @Test
    func `[SR-a12787a3bdfc/AK-s3gt] a tap on the line shows all of them`() throws {
        #expect(scenario.others()?.closing == nil)
        let step = try #require(scenario.others()?.step)
        let others = try #require(scenario.others(after: step))
        #expect(others.all.count == 5 && others.all.allSatisfy { $0.hours.content != nil })
        let closing = try #require(others.closing)
        #expect(closing.text == "This week" && closing.spoken == "Close the list")
        #expect(scenario.others(after: step, closing.step) == scenario.others())
        // From the titles of a calendar it leads to the same place.
        let titles = try #require(scenario.others(after: step, week("Choir"))?.closing)
        #expect(titles.spoken == "Close the titles" && titles.step == .close)
        #expect(scenario.others(after: step, week("Choir"), titles.step) == scenario.others())
    }

    @Test
    func `beside an open month the line shows all of them in this month`() throws {
        let month = Step.tap(.hours(.month))
        let step = try #require(scenario.others(after: month)?.step)
        let others = try #require(scenario.others(after: month, step))
        let closing = try #require(others.closing)
        #expect(others.name.title == "October" && closing.text == "October")
        #expect(scenario.others(after: month, step, closing.step)?.closing == nil)
    }

    @Test
    func `[SR-a12787a3bdfc/AK-x5mk] an open calendar that does not fit stands first`() throws {
        let list = Step.tap(.others(.week))
        let calendar = try #require(scenario.others(after: list)?.all.last)
        let line = line(of: 2, after: list, calendar.step)
        #expect(calendar.name == "Errands" && line?.figures.map(\.name) == ["Errands", "Garden"])
        #expect(line?.figures.first?.step == calendar.step && line?.rest?.text == "+3")
        #expect(self.line(of: 1, after: calendar.step)?.figures.map(\.name) == ["Errands"])
    }

    @Test
    func `an open calendar that fits keeps its place`() {
        let names = line(of: 2, after: week("Choir"))?.figures.map(\.name)
        #expect(names == ["Garden", "Choir"])
        let all = scenario.others(after: week("Errands"))?.lines.first
        #expect(all?.figures.map(\.name) == line(of: 5)?.figures.map(\.name))
        #expect(all?.figures.map(\.isOpen) == [false, false, false, false, true])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-vvr8] where all fit nothing is counted`() {
        scenario = Scenario()
        for title in ["Training", "Household"] {
            scenario.addOther(title, 8..<9, on: scenario.today)
        }
        let line = scenario.others()?.lines.first
        #expect(line?.figures.map(\.name) == ["Household", "Training"] && line?.rest == nil)
        #expect(line?.figures.map(\.hours) == [.known("1"), .known("1")])
    }

    @Test(arguments: [Place.Open.hours(.week), .attendance(.week), .attendance(.year)])
    func `[SR-a12787a3bdfc/AK-hhwq] [SR-a12787a3bdfc/AK-bzcg] days or a rate take their place`(
        open: Place.Open
    ) {
        #expect(scenario.others(after: .tap(open)) == nil)
        #expect(scenario.others(after: .tap(open), .tap(open)) == scenario.others())
    }

    @Test
    func `[SR-a12787a3bdfc/AK-w1q6] the settings take their place`() {
        let settings = Step.tap(.settings(nil))
        #expect(scenario.others(after: settings) == nil)
        #expect(scenario.others(after: settings, settings) == scenario.others())
    }
}
