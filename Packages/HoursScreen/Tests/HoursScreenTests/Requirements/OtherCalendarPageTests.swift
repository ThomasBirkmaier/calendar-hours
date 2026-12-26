import HoursCore
import Testing

@testable import HoursScreen

/// The events behind the titles of an other calendar.
struct OtherCalendarPageTests {
    private static let open = Step.tap(.other(CalendarID("Training"), .week))

    private var scenario = Scenario()
    private let tuesday = Day(13, 10, 2_026)
    private let run = Step.title(EventTitle("Run"))

    init() {
        scenario.calendars.append("Training")
        scenario.add("Run", on: tuesday, at(18)..<at(19, 30), in: "Training")
        scenario.add("Ride", on: Day(17, 10, 2_026), at(9)..<at(12), in: "Training")
    }

    /// Returns the titles of a period around a day, by default around today.
    private func titles(in unit: Period.Unit, at day: Day? = nil) -> [TitleRow] {
        scenario.other("Training", in: unit, at: day)?.titles.content ?? []
    }

    /// Returns a title of the period of today.
    private func title(_ name: String, in unit: Period.Unit) -> TitleRow? {
        titles(in: unit).first { $0.name == name }
    }

    @Test(arguments: Period.Unit.allCases)
    func `[SR-eb5ae3eec25f/AK-jcr4] a title opens its events with their days and times`(
        unit: Period.Unit
    ) {
        let total = Step.tap(.other(CalendarID("Training"), unit))
        #expect(scenario.eventsOfTitle(after: total).isEmpty)
        // Only the days of a year need their month.
        let day = unit == .year ? "Tue 13 Oct" : "Tue 13"
        #expect(scenario.eventsOfTitle(after: total, run) == [[day, "18:00 – 19:30"]])
    }

    @Test
    func `[SR-eb5ae3eec25f/AK-ckb2] a title closes its events again`() {
        let rows = scenario.titlePage(after: [Self.open, run])?.titles.content
        #expect(rows?.map(\.isOpen) == [false, true])
        #expect(rows?.map(\.step) == [.title(EventTitle("Ride")), run])
        #expect(scenario.eventsOfTitle(after: Self.open, run, run).isEmpty)
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-n42d] the only title is open by itself`() {
        scenario.events = []
        for day in [13, 15] {
            scenario.add("Run", on: Day(day, 10, 2_026), at(18)..<at(19), in: "Training")
        }
        let events = scenario.eventsOfTitle(after: Self.open)
        #expect(events == [["Tue 13", "18:00 – 19:00"], ["Thu 15", "18:00 – 19:00"]])
        let title = scenario.titlePage(after: [Self.open])?.titles.content?.first
        #expect(title?.isOpen == true && title?.step == nil)
        #expect(title?.days.map(\.count) == [1, 1])
        #expect(scenario.eventsOfTitle(after: Self.open, run) == events)
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-hy0s] an all-day event does not count`() {
        scenario.addAllDay("Rest week", on: tuesday...tuesday.advanced(by: 3), in: "Training")
        #expect(titles(in: .week).map(\.name) == ["Ride", "Run"])
    }

    @Test
    mutating func `the room of the day stays free while a title is open`() {
        let opened = scenario.titlePage(after: [Self.open, run])?.titles.content?.last
        #expect(opened?.day == nil && opened?.dayWhileClosed == "Tue 13")
        let closed = title("Run", in: .week)
        #expect(closed?.day == "Tue 13" && closed?.dayWhileClosed == "Tue 13")
        // How many events a title has is known without opening it.
        scenario.add("Run", on: tuesday, at(20)..<at(21), in: "Training")
        #expect(titles(in: .week).map(\.count) == [1, 2])
        // The only title never closes.
        scenario.events = []
        scenario.add("Run", on: tuesday, at(18)..<at(19), in: "Training")
        let only = title("Run", in: .week)
        #expect(only?.isOpen == true && only?.dayWhileClosed == nil)
    }

    @Test
    mutating func `a title is open in whatever spelling the period has`() {
        scenario.events = []
        for (title, day) in [(" RUN", 6), ("Run", 13), ("Ride", 13), ("Ride", 6)] {
            scenario.add(title, on: Day(day, 10, 2_026), at(18)..<at(19), in: "Training")
        }
        let month = Step.tap(.other(CalendarID("Training"), .month))
        // The first spelling by its text stands there, and the title has been chosen before it.
        #expect(scenario.eventsOfTitle(after: month, run).map { $0[0] } == ["Tue 6", "Tue 13"])
        #expect(scenario.eventsOfTitle(after: month, .title(EventTitle("Swim"))).isEmpty)
    }

    @Test
    func `the page gives the whole name and the room that hours need`() {
        let page = scenario.other("Training", in: .week)
        #expect(page?.name == .known("Training") && page?.noEvents == nil)
        #expect(page?.widestHours == "88.88")
        #expect(titles(in: .week).map(\.id) == [EventTitle("Ride"), EventTitle("Run")])
    }

    @Test(arguments: Period.Unit.allCases)
    mutating func `today is marked among the days of a title`(unit: Period.Unit) {
        scenario.add("Run", on: scenario.today, at(7)..<at(8), in: "Training")
        scenario.add("Run", on: scenario.today, at(9)..<at(10), in: "Training")
        let days = title("Run", in: unit)?.days
        #expect(days?.map(\.isToday) == [false, true] && days?.map(\.events.count) == [1, 2])
        #expect(days?.map(\.count) == [1, 2])
        #expect(days?.first?.name == "Tue 13 Oct")
    }

    @Test
    mutating func `an event from before the period stands on its first day`() {
        scenario.add("Camp", on: Day(11, 10, 2_026), at(20)..<at(30), in: "Training")
        #expect(title("Camp", in: .week)?.texts == ["Camp", "Mon 12", "6"])
        #expect(title("Camp", in: .week)?.events == [["Mon 12", "Sun 20:00 – 06:00"]])
        #expect(title("Camp", in: .month)?.texts == ["Camp", "Sun 11", "10"])
        #expect(title("Camp", in: .month)?.events == [["Sun 11", "20:00 – Mon 06:00"]])
        scenario.add("Party", on: Day(31, 12, 2_025), at(20)..<at(30), in: "Training")
        #expect(title("Party", in: .year)?.texts == ["Party", "Thu 1 Jan", "6"])
        #expect(title("Party", in: .year)?.events == [["Thu 1 Jan", "Wed 20:00 – 06:00"]])
    }

    @Test
    func `a period without an event says so, one that has not been read says nothing`() {
        let earlier = scenario.other("Training", in: .week, at: Day(1, 10, 2_026))
        #expect(earlier?.titles == .known([]) && earlier?.noEvents == "No events")
        let unread = scenario.other("Training", in: .week, at: Day(1, 1, 2_050))
        #expect(unread?.titles == .waiting && unread?.noEvents == nil)
    }

    @Test
    mutating func `other calendars keep their titles without the work calendar`() {
        scenario.removeCalendar(Scenario.work)
        #expect(titles(in: .week).count == 2)
        scenario.access = .denied
        #expect(scenario.other("Training", in: .week)?.titles == .withheld(.accessDenied))
    }

    @Test
    mutating func `a calendar that has gone has no page any more`() {
        #expect(scenario.home(after: [Self.open]).figures?.opened != nil)
        scenario.removeCalendar("Training")
        #expect(scenario.home(after: [Self.open]) == scenario.home(after: []))
    }
}
