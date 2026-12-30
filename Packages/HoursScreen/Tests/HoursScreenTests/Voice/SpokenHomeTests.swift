import HoursCore
import Testing

@testable import HoursScreen

/// What VoiceOver comes to while nothing is open.
struct SpokenHomeTests {
    private let week = "This week, 12 to 18 October"
    /// The buttons at the end.
    private let buttons = ["How it counts", "Calendars and rules"]

    private var scenario = Scenario()

    private var days: ClosedRange<Day> { Period(.week, containing: scenario.today).days }

    init() throws {
        try scenario.setTarget(36)
        scenario.select("Good Friday", in: .holidays)
    }

    @Test
    mutating func `the figures come from the top to the bottom`() {
        scenario.addOrdinaryDays(days)
        scenario.addOther("Training", 18..<20, on: scenario.today)
        #expect(
            scenario.elements().map(\.spoken) == [
                "\(week): actual 37.5 hours, target 36 hours",
                "\(week): 60 percent on site",
                "October: actual 37.5 hours, target 158.4 hours, target up to today 72 hours",
                "October: 60 percent on site",
                "2026: actual 37.5 hours, target 1,879.2 hours, target up to today 1,476 hours",
                "2026: 60 percent on site", "Training, \(week): 2 hours",
            ] + buttons
        )
        #expect(
            scenario.elements().prefix(3).map(\.tap) == [
                .step(.tap(.hours(.week))), .step(.tap(.attendance(.week))),
                .step(.tap(.hours(.month))),
            ]
        )
    }

    @Test
    mutating func `a missing calendar is spoken once and leads to the choice of another one`() {
        scenario.removeCalendar(Scenario.vacation)
        let elements = scenario.elements(.hours(.week))
        let spoken = elements.map(\.spoken)
        #expect(
            scenario.aboveMonth(.hours(.week)).prefix(4) == [
                "\(week): actual 0 hours", "Vacation calendar missing: Vacation", "Choose",
                "Monday, 12 October: no work, no commute",
            ]
        )
        #expect(elements[2].tap == .step(.tap(.settings(.calendars(.vacation)))))
        #expect(spoken.count { $0.contains("missing") } == 1)
    }

    @Test
    mutating func `what needs an answer stands before the buttons`() {
        let friday = Day(3, 4, 2_026)
        scenario.addAllDay("Good Friday", on: friday...friday, in: Scenario.holidays)
        scenario.select("Good Friday", in: .holidays, isSelected: false)
        scenario.memory.isStored = false
        let elements = scenario.elements().suffix(4)
        #expect(
            elements.map(\.spoken)
                == ["Last change not saved", "Which holidays are off?"] + buttons
        )
        #expect(
            elements.prefix(2).map(\.tap) == [nil, .step(.tap(.settings(.titles(.holidays))))]
        )
    }

    @Test
    mutating func `“Start” says when it asks first`() {
        let friday = Day(3, 4, 2_026)
        scenario.settings = SettingsDocument()
        scenario.addAllDay("Good Friday", on: friday...friday, in: Scenario.holidays)
        let start = { [scenario] (question: Place.Question?) in
            scenario.elements(.settings(question)).last?.spoken
        }
        #expect(start(nil) == "Start, asks which holidays are off")
        #expect(start(.titles(.holidays)) == "Start")
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-s6xj] what stands at the foot is apart`() throws {
        scenario.memory.isStored = false
        let home = scenario.home(after: [.tap(.hours(.month))])
        let spoken = SpokenHome(home)
        #expect(spoken.foot.map(\.spoken) == ["Last change not saved"] + buttons)
        let weeks = try #require(home.figures?.parts?.content)
        #expect(spoken.figures.suffix(weeks.count).map(\.spoken) == weeks.map(\.spoken))
        #expect(spoken.elements == spoken.figures + spoken.foot)
        let next = SpokenHome(scenario.home(after: [.move(1)]))
        #expect(next.foot.map(\.spoken) == ["Go to Today"] + buttons)
        scenario.access = .denied
        let page = SpokenHome(scenario.home(after: []))
        #expect(page.figures.first?.spoken == "No calendar access")
        #expect(
            page.foot.map(\.spoken)
                == ["Privacy policy", "Delete all settings", "Last change not saved"]
        )
    }

    @Test
    func `in another week the way back to today comes before the other buttons`() {
        let elements = SpokenHome(scenario.home(after: [.move(1)])).elements
        #expect(elements.suffix(3).map(\.spoken) == ["Go to Today"] + buttons)
        #expect(elements.dropLast(2).last?.tap == .step(.today))
    }

    @Test
    mutating func `without access there is only the reason and the way to it`() {
        scenario.access = .undecided
        #expect(
            scenario.elements().map(\.spoken) == [
                "No calendar access",
                "Hours are read from your calendars. Nothing is ever changed there.", "Continue",
                "Privacy policy",
            ]
        )
        #expect(scenario.elements().map(\.tap) == [nil, nil, .accessQuestion, .privacyPolicy])
        scenario.memory.isStored = false
        #expect(scenario.elements().last?.spoken == "Last change not saved")
    }

    @Test(
        arguments: [
            .hours(.week), .hours(.year), .attendance(.year),
            .other(CalendarID("Training"), .week),
        ] as [Place.Open]
    )
    func `before the first reading only the buttons speak`(open: Place.Open) {
        let unread = scenario.unread
        var screen = Screen.on(scenario.today)
        screen.take(.tap(open), at: start)
        let page = HomePage(screen, at: start, scenario.shown, unread, .british)
        #expect(SpokenHome(page).elements.map(\.spoken) == buttons)
        screen.take(.day(scenario.today), at: start)
        let rest = screen.restsFrom(at: start)
        let day = HomePage(screen, at: rest, scenario.shown, unread, .british)
        #expect(SpokenHome(day).elements.first?.spoken == "Wednesday, 14 October")
    }
}
