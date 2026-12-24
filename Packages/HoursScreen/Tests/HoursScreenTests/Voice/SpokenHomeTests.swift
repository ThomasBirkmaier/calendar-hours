import HoursCore
import Testing

@testable import HoursScreen

struct SpokenHomeTests {
    private static let week = "This week, 12 to 18 October"

    private var scenario = Scenario()

    private var days: ClosedRange<Day> { Period(.week, containing: scenario.today).days }

    init() throws {
        try scenario.setTarget(36)
    }

    /// The sentences in the order in which VoiceOver comes to them.
    private func sentences(open: Place.Open? = nil) -> [String] {
        SpokenHome(scenario.week(), open: open).elements.map(\.spoken)
    }

    @Test
    mutating func `the hours come before the attendance rate`() {
        scenario.addOrdinaryDays(days)
        let elements = SpokenHome(scenario.week(), open: nil).elements
        #expect(
            elements.map(\.spoken) == [
                "\(Self.week): actual 37.5 hours, target 36 hours",
                "\(Self.week): 60 percent on site",
            ]
        )
        #expect(
            elements.map(\.tap) == [
                .step(.tap(.hours(.week))), .step(.tap(.attendance(.week))),
            ]
        )
    }

    @Test
    mutating func `the opened week says its difference behind its hours`() {
        scenario.addOrdinaryDays(days)
        let sentences = sentences(open: .hours(.week))
        #expect(sentences.count == 3)
        #expect(sentences[1] == "\(Self.week): 1.5 hours over the target")
        #expect(SpokenHome(scenario.week(), open: .hours(.week)).elements[1].tap == nil)
        #expect(self.sentences(open: .hours(.month)).count == 2)
    }

    @Test
    func `without a target the opened week has no difference`() {
        var scenario = scenario
        scenario.settings = Scenario().settings
        let elements = SpokenHome(scenario.week(), open: .hours(.week)).elements
        #expect(
            elements.map(\.spoken) == [
                "\(Self.week): actual 0 hours", "\(Self.week): no recorded days",
                "Nothing recorded",
            ]
        )
    }

    @Test
    mutating func `days off follow the figures that they explain`() {
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        #expect(sentences().last == "Wednesday: Vacation, Hiking")
    }

    @Test
    mutating func `a missing calendar is spoken once and leads to the choice of another one`() {
        scenario.removeCalendar(Scenario.vacation)
        let elements = SpokenHome(scenario.week(), open: .hours(.week)).elements
        #expect(
            elements.map(\.spoken) == [
                "\(Self.week): actual 0 hours", "Vacation calendar missing", "Choose another",
            ]
        )
        #expect(elements.last?.tap == .step(.tap(.settings(.calendars(.vacation)))))
    }

    @Test
    mutating func `without access there is only the reason and the way to it`() {
        scenario.access = .undecided
        let elements = SpokenHome(scenario.week(), open: nil).elements
        #expect(
            elements.map(\.spoken) == [
                "No calendar access",
                "Hours are read from your calendars. Nothing is ever changed there.", "Continue",
            ]
        )
        #expect(elements.map(\.tap) == [nil, nil, .accessQuestion])
    }

    @Test
    func `before the first reading there is nothing to say about the week`() {
        let page = WeekPage(of: scenario.today, Facts(nil, at: scenario.moment), .british)
        #expect(SpokenHome(page, open: .hours(.week)).elements.isEmpty)
    }
}
