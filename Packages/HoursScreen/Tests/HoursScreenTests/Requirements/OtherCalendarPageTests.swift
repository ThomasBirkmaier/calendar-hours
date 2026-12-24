import HoursCore
import Testing

@testable import HoursScreen

/// The events behind the hours of an other calendar.
struct OtherCalendarPageTests {
    private var scenario = Scenario()
    private let tuesday = Day(13, 10, 2_026)

    init() {
        scenario.calendars.append("Training")
        scenario.add("Run", on: tuesday, at(18)..<at(19, 30), in: "Training")
        scenario.add("Ride", on: Day(17, 10, 2_026), at(9)..<at(12), in: "Training")
    }

    /// Returns the day, the title and the times of each event of a period around today.
    private func events(in unit: Period.Unit) -> [[String]] {
        let days = scenario.other("Training", in: unit)?.days.content ?? []
        return days.flatMap { day in day.events.map { [day.name, $0.title, $0.times] } }
    }

    @Test(arguments: Period.Unit.allCases)
    func `[SR-eb5ae3eec25f/AK-jcr4] the events stand with their days and times`(unit: Period.Unit) {
        #expect(
            events(in: unit) == [
                ["Tue 13 Oct", "Run", "18:00 – 19:30"], ["Sat 17 Oct", "Ride", "09:00 – 12:00"],
            ]
        )
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-hy0s] an all-day event does not count`() {
        scenario.addAllDay("Rest week", on: tuesday...tuesday.advanced(by: 3), in: "Training")
        #expect(events(in: .week).map { $0[1] } == ["Run", "Ride"])
    }

    @Test
    func `the page gives the whole name, and the days are spoken with their events`() {
        let page = scenario.other("Training", in: .week)
        #expect(page?.name == .known("Training") && page?.noEvents == nil)
        #expect(
            page?.days.content?.first?.spoken == "Tuesday, 13 October: Run from 18:00 to 19:30"
        )
    }

    @Test
    mutating func `an event from before the period stands on its first day`() {
        scenario.add("Camp", on: Day(11, 10, 2_026), at(20)..<at(30), in: "Training")
        #expect(events(in: .week).first == ["Mon 12 Oct", "Camp", "Sun 20:00 – 06:00"])
        #expect(events(in: .month).first == ["Sun 11 Oct", "Camp", "20:00 – Mon 06:00"])
    }

    @Test
    func `a period without an event says so, one that has not been read says nothing`() {
        let earlier = scenario.other("Training", in: .week, at: Day(1, 10, 2_026))
        #expect(earlier?.days == .known([]) && earlier?.noEvents == "No events")
        let unread = scenario.other("Training", in: .week, at: Day(1, 1, 2_050))
        #expect(unread?.days == .waiting && unread?.noEvents == nil)
    }

    @Test
    mutating func `other calendars keep their events without the work calendar`() {
        scenario.removeCalendar(Scenario.work)
        #expect(events(in: .week).count == 2)
        scenario.access = .denied
        #expect(scenario.other("Training", in: .week)?.days == .withheld(.accessDenied))
    }

    @Test
    mutating func `a calendar that has gone has no name and no events`() {
        scenario.removeCalendar("Training")
        let page = scenario.other("Training", in: .week)
        #expect(page?.name == .nothing && page?.noEvents == "No events")
    }

    @Test
    func `nothing else has a breakdown`() {
        let others: [Place.Open] = [.others(.week), .settings(nil), .rules]
        #expect(others.allSatisfy { scenario.breakdown(of: $0) == nil })
    }
}
