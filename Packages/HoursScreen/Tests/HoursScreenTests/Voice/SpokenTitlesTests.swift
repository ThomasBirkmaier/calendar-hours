import HoursCore
import Testing

@testable import HoursScreen

/// What VoiceOver comes to among the titles of a calendar and of the work.
struct SpokenTitlesTests {
    private static let leisure = Step.tap(.other(CalendarID("Leisure"), .month))
    private static let work = Step.tap(.work(.month))

    private var scenario = Scenario()

    init() {
        scenario.calendars.append("Leisure")
        scenario.addOther("Study", 18..<20, on: scenario.today)
        for (day, end) in [(3, at(9, 45)), (10, at(10)), (17, at(9, 45))] {
            scenario.add("Fishing", on: Day(day, 10, 2_026), at(6)..<end, in: "Leisure")
        }
        scenario.add("Concert", on: Day(23, 10, 2_026), at(20)..<at(22), in: "Leisure")
        scenario.add("Focus", on: Day(1, 10, 2_026), at(8)..<at(12))
        scenario.add("Focus", on: Day(2, 10, 2_026), at(8)..<at(12))
    }

    /// Returns what VoiceOver comes to from the line of the calendars on.
    private func elements(after steps: Step...) -> [SpokenHome.Element] {
        SpokenHome(scenario.home(after: steps)).calendars
    }

    @Test
    func `[SR-c7b9b036cd57/AK-m7hm] a title is spoken with its hours`() {
        let elements = elements(after: Self.leisure)
        #expect(
            elements.map(\.spoken).prefix(4) == [
                "Leisure, October: 13.5 hours", "Fishing, 11.5 hours",
                "Concert, Friday, 23 October, 2 hours", "Close the titles",
            ]
        )
        #expect(elements[1].tap == .step(.title(EventTitle("Fishing"))))
        #expect(elements.prefix(4).map(\.disclosure) == [.open, .closed, .closed, nil])
    }

    @Test
    func `the days of the open title follow it`() {
        let elements = elements(after: Self.leisure, .title(EventTitle("Fishing")))
        #expect(
            elements.map(\.spoken)[1...5] == [
                "Fishing, 11.5 hours", "Saturday, 3 October: Fishing from 06:00 to 09:45",
                "Saturday, 10 October: Fishing from 06:00 to 10:00",
                "Saturday, 17 October: Fishing from 06:00 to 09:45",
                "Concert, Friday, 23 October, 2 hours",
            ]
        )
        #expect(elements[1].disclosure == .open && elements[2...4].allSatisfy { $0.tap == nil })
    }

    @Test
    func `the only title is a text, and those of the work follow its hours`() {
        let elements = elements(after: .tap(.hours(.month)), Self.work)
        #expect(
            elements.map(\.spoken).prefix(5) == [
                "Work, October: 8 hours", "Focus, 8 hours",
                "Thursday, 1 October: Focus from 08:00 to 12:00",
                "Friday, 2 October: Focus from 08:00 to 12:00", "Close the titles",
            ]
        )
        #expect(elements[0].disclosure == .open && elements[0].tap == .step(.tap(.others(.month))))
        #expect(elements[1].tap == nil && elements[1].disclosure == nil)
    }

    @Test
    func `the work is spoken only while it stands on the screen`() {
        let steps: [[Step]] = [
            [], [.tap(.hours(.week))], [.tap(.hours(.month))], [Self.leisure],
            [.tap(.attendance(.month))], [.tap(.settings(nil))],
        ]
        let pages = steps.map { SpokenHome(scenario.home(after: $0)) }
        let windows = [nil, .tap(.hours(.month)), Self.work, Self.leisure]
            .compactMap { scenario.figures(in: 1_120, after: [$0]).map(HomePage.figures) }
            .map { SpokenHome($0) }
        #expect(windows.count == 4)
        for spoken in pages + windows {
            #expect(!spoken.elements.contains { $0.spoken.hasPrefix("Work") })
        }
        #expect(elements(after: .tap(.others(.month))).first?.spoken == "Work, October: 8 hours")
    }

    @Test
    func `a month without events says so behind the hours of the work`() {
        let elements = elements(after: Self.work, .move(1))
        #expect(
            elements.map(\.spoken).prefix(2) == ["Work, November: 0 hours", "No events"]
        )
    }
}
