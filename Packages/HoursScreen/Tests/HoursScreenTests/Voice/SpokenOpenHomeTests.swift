import HoursCore
import Testing

@testable import HoursScreen

/// What VoiceOver comes to once something has been opened.
struct SpokenOpenHomeTests {
    private let week = "This week, 12 to 18 October"

    private var scenario = Scenario()

    private var days: ClosedRange<Day> { Period(.week, containing: scenario.today).days }

    init() throws {
        try scenario.setTarget(36)
        scenario.select("Good Friday", in: .holidays)
    }

    @Test
    mutating func `the opened week says its difference and its days before the month`() {
        scenario.addOrdinaryDays(days)
        let spoken = scenario.aboveMonth(.hours(.week))
        #expect(spoken.count == 8 && spoken[1] == "\(week): 1.5 hours over the target")
        #expect(spoken[3].hasPrefix("Monday, 12 October: 8.5 hours, home, Project"))
        let elements = scenario.elements(.hours(.week))
        #expect(elements[1].tap == nil && elements[3].tap == .step(.day(days.lowerBound)))
        #expect(scenario.aboveMonth(.hours(.month)).count == 2)
    }

    @Test
    func `without a target the opened week has no difference`() {
        var scenario = scenario
        scenario.settings = Scenario().settings
        scenario.select("Good Friday", in: .holidays)
        #expect(SpokenHome(scenario.home(after: [])).elements[2].spoken == "Nothing recorded")
        let elements = SpokenHome(scenario.home(after: [.tap(.hours(.week))])).elements
        #expect(
            elements.prefix(4).map(\.spoken) == [
                "\(week): actual 0 hours", "\(week): no days yet", "Nothing recorded",
                "Monday, 12 October: no work, no commute",
            ]
        )
    }

    @Test
    mutating func `days off are explained once, below the week or by its opened days`() {
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        #expect(scenario.aboveMonth().last == "Wednesday: Vacation, Hiking")
        let opened = scenario.aboveMonth(.hours(.week)).filter { $0.contains("Hiking") }
        #expect(opened == ["Wednesday, 14 October: Vacation, Hiking"])
    }

    @Test
    mutating func `an open rate says what it is made of`() {
        scenario.setGoal(60)
        scenario.record(Month(10, of: 2_026), onSite: 12, atHome: 9)
        let elements = scenario.elements(.attendance(.month))
        let spoken = elements.map(\.spoken)
        #expect(spoken.contains("October: 12 on site, 9 home"))
        #expect(spoken.contains("October: 57 percent on site, 2 more days on site needed"))
        #expect(!spoken.contains("October: 2 more days on site needed"))
        #expect(spoken.contains("Thursday, 1 October: on site"))
        #expect(scenario.elements(.attendance(.year)).contains { $0.spoken.hasPrefix("January: ") })
        #expect(!scenario.elements().contains { $0.spoken == "October: 12 on site, 9 home" })
    }

    @Test
    mutating func `the parts of a year stand at the end and the titles below their calendar`() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        scenario.addOther("Choir", 18..<19, on: scenario.today)
        let calendar = Place.Open.other(CalendarID("Training"), .month)
        #expect(
            scenario.elements(.hours(.year)).contains { $0.spoken == "October: actual 0 hours" }
        )
        let titles = scenario.elements(calendar).dropFirst(7).prefix(6).map(\.spoken)
        #expect(
            titles == [
                "Work, October", "Training, October: 2 hours",
                "Event, Wednesday, 14 October, 2 hours",
                "Wednesday, 14 October: Event from 18:00 to 20:00", "Choir, October: 1 hour",
                "Week 40, 28 September to 4 October: no hours",
            ]
        )
        let empty = SpokenHome(scenario.home(after: [.tap(calendar), .move(-1)])).elements
        #expect(empty.contains { $0.spoken == "No events" })
    }

    @Test
    mutating func `what a line of calendars leaves out opens their list, which can be closed`() {
        for title in ["Training", "Choir", "Study"] {
            scenario.addOther(title, 18..<20, on: scenario.today)
        }
        let list = Step.tap(.others(.week))
        for (count, words) in [(1, "2 more calendars"), (2, "1 more calendar"), (3, nil)] {
            let page = scenario.home(after: [])
            let line = page.figures?.others?.lines.first { $0.figures.count == count }
            let elements = SpokenHome(page, showing: line).elements.filter { $0.tap == .step(list) }
            #expect(elements.map(\.spoken) == [words].compactMap(\.self))
        }
        let closing = scenario.elements(.others(.week)).filter { $0.tap == .step(list) }
        #expect(closing.map(\.spoken) == ["Close the list"])
    }

    @Test
    mutating func `the titles of a calendar are not spoken before they have been read`() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let training = Step.tap(.other(CalendarID("Training"), .week))
        let later = Step.visit(week: Weeks.number(of: Day(1, 1, 2_050)))
        let spoken = SpokenHome(scenario.home(after: [training, later])).elements.map(\.spoken)
        #expect(spoken.first == "Training, Week 52, 27 December to 2 January")
        #expect(!spoken.contains("No events"))
    }

    @Test
    mutating func `a day that is on show says its events`() {
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        scenario.add("Call", on: scenario.today, at(9)..<at(10))
        let home = { (day: Day, scenario: Scenario) in
            SpokenHome(scenario.home(after: [.day(day)])).elements.map(\.spoken)
        }
        let spoken = home(scenario.today, scenario)
        #expect(spoken.contains("Wednesday, 14 October: Vacation, Hiking"))
        #expect(spoken.contains("Call from 09:00 to 10:00"))
        let monday = home(days.lowerBound, scenario)
        #expect(monday.contains("Monday, 12 October: no work, no commute"))
    }

    @Test
    func `what can be opened says whether it is open`() {
        var scenario = scenario
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let rest = scenario.elements()
        #expect(rest.count { $0.disclosure?.words == "Closed" } == 8)
        #expect(rest.filter { $0.disclosure == nil }.map(\.spoken).last == "Calendars and rules")
        let open = { [scenario] (steps: [Step]) in
            SpokenHome(scenario.home(after: steps)).elements
                .filter { $0.disclosure?.words == "Open" }
                .compactMap { $0.spoken.split(separator: ":").first }
        }
        let training = Place.Open.other(CalendarID("Training"), .week)
        #expect(open([.tap(training)]) == ["Training, This week, 12 to 18 October"])
        #expect(
            open([.tap(.hours(.week)), .day(scenario.today), .rules])
                == ["This week, 12 to 18 October", "Wednesday, 14 October", "How it counts"]
        )
        #expect(open([.tap(.attendance(.year))]) == ["2026"])
    }
}
