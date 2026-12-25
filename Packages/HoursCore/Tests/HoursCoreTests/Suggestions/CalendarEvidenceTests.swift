import HoursCore
import Testing

/// What the events of a calendar say about its use, on Wednesday, 13 January 2027.
struct CalendarEvidenceTests {
    private static let nothing = Array(repeating: Duration.zero, count: 7)

    private var scenario = Scenario()
    /// The Monday of the last whole week.
    private let monday = Day.monday.advanced(by: -7)

    private var evidence: [CalendarID: CalendarEvidence] {
        CalendarEvidence.all(in: scenario.events, clock: scenario.clock, today: .wednesday)
    }

    private func order(for role: CalendarRole) -> [String] {
        let calendars = [Scenario.household, Scenario.work, Scenario.training]
            .map { calendar in
                DeviceCalendar(
                    id: calendar,
                    description: .init(title: calendar.rawValue, account: "Cloud"),
                )
            }
        return CalendarEvidence.sorted(calendars, for: role, by: evidence).map(\.id.rawValue)
    }

    @Test
    mutating func `the hours are those of an average week of the last four`() throws {
        for week in 0..<4 {
            scenario.addWork(on: [monday.advanced(by: -7 * week)])
        }
        scenario.add("Project", on: monday.advanced(by: 5), at(10)..<at(12))
        let office = try #require(evidence[Scenario.work])
        #expect(office.hoursOfDays.first == .hours(8))
        #expect(office.hoursOfDays[5] == .seconds(1_800))
        #expect(office.hours == .hours(8) + .seconds(1_800))
    }

    @Test
    mutating func `this week and earlier ones say nothing`() {
        scenario.addWork(on: [.monday, monday.advanced(by: -28)])
        #expect(evidence[Scenario.work]?.hoursOfDays == Self.nothing)
    }

    @Test
    mutating func `an event over the edge of the four weeks counts with its part`() {
        scenario.add("Release", on: monday.advanced(by: 6), at(20)..<at(28))
        #expect(evidence[Scenario.work]?.hours == .hours(1))
    }

    @Test
    mutating func `a role changes nothing and overlapping events count once`() {
        for calendar in [Scenario.vacation, Scenario.training] {
            scenario.add("Running", on: monday, at(8)..<at(12), in: calendar)
            scenario.add("Running", on: monday, at(10)..<at(12), in: calendar)
            #expect(evidence[calendar]?.hours == .hours(1))
        }
    }

    @Test
    mutating func `the full days are the weekdays of this year, each one once`() {
        scenario.addAllDay("Hiking", on: Day(28, in: .december2026) ... .monday)
        scenario.addAllDay("Moving", on: .monday ... .monday)
        scenario.addAllDay("Hiking", on: Day(1, in: .december2026)...Day(2, in: .december2026))
        scenario.add("Party", on: .tuesday, at(18)..<at(20), in: Scenario.vacation)
        #expect(evidence[Scenario.vacation]?.fullDays == 7)
    }

    @Test
    func `a calendar without events has no evidence`() {
        #expect(evidence.isEmpty)
    }

    @Test
    mutating func `calendars for which more speaks come first, equal ones by name`() {
        #expect(order(for: .work) == ["household", "training", "work"])
        scenario.add("Project", on: monday, at(8)..<at(12))
        scenario.addAllDay("Camp", on: .monday ... .tuesday, in: Scenario.training)
        #expect(order(for: .work) == ["work", "household", "training"])
        #expect(order(for: .commute) == order(for: .work))
        #expect(order(for: .vacation) == ["training", "household", "work"])
        #expect(order(for: .holidays) == order(for: .vacation))
    }
}
