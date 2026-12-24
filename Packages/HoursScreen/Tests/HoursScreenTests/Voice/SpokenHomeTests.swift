import HoursCore
import Testing

@testable import HoursScreen

struct SpokenHomeTests {
    private static let week = "This week, 12 to 18 October"
    /// The buttons at the end.
    private static let buttons = ["How it counts", "Calendars and rules"]

    private var scenario = Scenario()

    private var days: ClosedRange<Day> { Period(.week, containing: scenario.today).days }

    init() throws {
        try scenario.setTarget(36)
        scenario.select("Good Friday", in: .holidays)
    }

    /// Returns what VoiceOver comes to at rest or once something has been opened.
    private func elements(_ open: Place.Open? = nil) -> [SpokenHome.Element] {
        SpokenHome(scenario.home(after: [open.map(Step.tap)])).elements
    }

    /// Returns what it speaks before it comes to the month.
    private func aboveMonth(_ open: Place.Open? = nil) -> [String] {
        elements(open).map(\.spoken).prefix { !$0.hasPrefix("October") }.map(\.self)
    }

    @Test
    mutating func `the figures come from the top to the bottom`() {
        scenario.addOrdinaryDays(days)
        scenario.addOther("Training", 18..<20, on: scenario.today)
        #expect(
            elements().map(\.spoken) == [
                "\(Self.week): actual 37.5 hours, target 36 hours",
                "\(Self.week): 60 percent on site",
                "October: actual 37.5 hours, target 158.4 hours, target up to today 72 hours",
                "October: 60 percent on site",
                "2026: actual 37.5 hours, target 1,879.2 hours, target up to today 1,476 hours",
                "2026: 60 percent on site", "Training, \(Self.week): 2 hours",
            ] + Self.buttons
        )
        #expect(
            elements().prefix(3).map(\.tap) == [
                .step(.tap(.hours(.week))), .step(.tap(.attendance(.week))),
                .step(.tap(.hours(.month))),
            ]
        )
    }

    @Test
    mutating func `the opened week says its difference, and its days follow the year`() {
        scenario.addOrdinaryDays(days)
        #expect(aboveMonth(.hours(.week))[1] == "\(Self.week): 1.5 hours over the target")
        let elements = elements(.hours(.week))
        #expect(elements[1].tap == nil && elements.count == 14)
        #expect(elements[7].spoken.hasPrefix("Monday, 12 October: 8.5 hours, home, Project"))
        #expect(elements[7].tap == .step(.day(days.lowerBound)))
        #expect(aboveMonth(.hours(.month)).count == 2)
    }

    @Test
    func `without a target the opened week has no difference`() {
        var scenario = scenario
        scenario.settings = Scenario().settings
        scenario.select("Good Friday", in: .holidays)
        let elements = SpokenHome(scenario.home(after: [.tap(.hours(.week))])).elements
        #expect(
            elements.prefix(3).map(\.spoken) == [
                "\(Self.week): actual 0 hours", "\(Self.week): no recorded days",
                "Nothing recorded",
            ]
        )
    }

    @Test
    mutating func `days off are explained once, below the week or by its opened days`() {
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        #expect(aboveMonth().last == "Wednesday: Vacation, Hiking")
        #expect(aboveMonth(.hours(.week)).last == "\(Self.week): 100 percent on site")
        let opened = elements(.hours(.week)).map(\.spoken)
        #expect(opened.contains("Wednesday, 14 October: Vacation, Hiking"))
    }

    @Test
    mutating func `an open rate says what it is made of`() {
        scenario.setGoal(60)
        scenario.record(Month(10, of: 2_026), onSite: 12, atHome: 9)
        let elements = elements(.attendance(.month))
        let spoken = elements.map(\.spoken)
        #expect(spoken.contains("October: 12 on site, 9 home"))
        #expect(spoken.contains("October: 2 more days on site needed"))
        #expect(spoken.contains("Thursday, 1 October: on site"))
        #expect(self.elements(.attendance(.year)).contains { $0.spoken.hasPrefix("January: ") })
        #expect(!self.elements().contains { $0.spoken == "October: 12 on site, 9 home" })
    }

    @Test
    mutating func `the parts of a year and the events of a calendar follow the figures`() {
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let calendar = Place.Open.other(CalendarID("Training"), .month)
        #expect(elements(.hours(.year)).contains { $0.spoken == "October: actual 0 hours" })
        let events = elements(calendar).filter { $0.tap == nil }.map(\.spoken)
        #expect(events == ["Nothing recorded", "Wednesday, 14 October: Event from 18:00 to 20:00"])
        let empty = SpokenHome(scenario.home(after: [.tap(calendar), .move(-1)])).elements
        #expect(empty.contains { $0.spoken == "No events" })
        #expect(elements(.others(.week)).contains { $0.spoken == "Close the list" })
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
    mutating func `a missing calendar is spoken once and leads to the choice of another one`() {
        scenario.removeCalendar(Scenario.vacation)
        let elements = elements(.hours(.week))
        let spoken = elements.map(\.spoken)
        #expect(
            aboveMonth(.hours(.week)) == [
                "\(Self.week): actual 0 hours", "Vacation calendar missing", "Choose another",
            ]
        )
        #expect(elements[2].tap == .step(.tap(.settings(.calendars(.vacation)))))
        #expect(spoken.count { $0.contains("missing") } == 1)
    }

    @Test
    mutating func `what needs an answer comes first`() {
        scenario.select("Good Friday", in: .holidays, isSelected: false)
        scenario.isStored = false
        #expect(
            elements().prefix(3).map(\.spoken) == [
                "The last change could not be saved.", "Which holidays are days off?", "Choose",
            ]
        )
    }

    @Test
    mutating func `without access there is only the reason and the way to it`() {
        scenario.access = .undecided
        #expect(
            elements().map(\.spoken) == [
                "No calendar access",
                "Hours are read from your calendars. Nothing is ever changed there.", "Continue",
            ]
        )
        #expect(elements().map(\.tap) == [nil, nil, .accessQuestion])
    }

    @Test(
        arguments: [
            .hours(.week), .hours(.year), .attendance(.year),
            .other(CalendarID("Training"), .week),
        ] as [Place.Open]
    )
    func `before the first reading only the buttons speak`(open: Place.Open) {
        let unread = Facts(nil, at: scenario.moment)
        var screen = Screen.on(scenario.today)
        screen.take(.tap(open), at: start)
        let page = HomePage(screen, at: start, scenario.shown, unread, .british)
        #expect(SpokenHome(page).elements.map(\.spoken) == Self.buttons)
        screen.take(.day(scenario.today), at: start)
        let day = HomePage(screen, at: start, scenario.shown, unread, .british)
        #expect(SpokenHome(day).elements.first?.spoken == "Wednesday, 14 October")
    }
}
