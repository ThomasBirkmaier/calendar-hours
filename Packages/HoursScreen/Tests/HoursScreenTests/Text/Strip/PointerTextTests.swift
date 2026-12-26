import HoursCore
import Testing

@testable import HoursScreen

/// What the label of a pointer says.
struct PointerTextTests {
    private static let training = "Training"
    private let day = Day(6, 10, 2_026)

    /// Creates two ordinary weeks from 5 October on with a target of 36 hours.
    private func scenario() throws -> Scenario {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(5, 10, 2_026)...Day(16, 10, 2_026))
        try scenario.setTarget(36)
        return scenario
    }

    /// Returns all forms of what is read, with the words that stand out in brackets.
    private func forms(
        _ scenario: Scenario,
        _ read: Pointed,
        with calendar: String? = nil,
    ) -> [String] {
        scenario.picture.texts.forms(of: read, with: calendar.map(CalendarID.init))
            .map { form in
                form.map { $0.kind == .figure ? "[\($0.text)]" : $0.text }.joined(separator: " ")
            }
    }

    private func week(_ day: Day) -> Pointed { .week(Weeks.number(of: day)) }

    @Test
    func `a week says its hours, its target and its attendance rate, then less of it`() throws {
        var scenario = try scenario()
        #expect(
            forms(scenario, week(day)) == [
                "5 – 11 Oct [37.5] / 36 [60%]", "5 – 11 Oct [37.5] / 36",
                "5 – 11 Oct [37.5]",
            ]
        )
        // A week that lies ahead has no rate yet.
        #expect(
            forms(scenario, week(Day(20, 10, 2_026))).first == "19 – 25 Oct [0] / 36"
        )
        // Without a commute title nothing tells of days on site, and its events are work.
        scenario.select("Commute", in: .commute, isSelected: false)
        #expect(
            Set(forms(scenario, week(day))) == ["5 – 11 Oct [39.8] / 36", "5 – 11 Oct [39.8]"]
        )
    }

    @Test
    func `without a target the unit stands behind the hours`() {
        var scenario = Scenario()
        scenario.addOrdinaryDays(day...day)
        #expect(
            forms(scenario, week(day)).suffix(2) == ["5 – 11 Oct [7.5] h", "5 – 11 Oct [7.5]"]
        )
        #expect(forms(scenario, week(Day(20, 10, 2_026))).first == "19 – 25 Oct [0] h")
    }

    @Test
    func `a week without a working day is off`() throws {
        var scenario = try scenario()
        scenario.addAllDay("Away", on: Day(19, 10, 2_026)...Day(23, 10, 2_026))
        #expect(forms(scenario, week(Day(20, 10, 2_026))) == ["19 – 25 Oct [Off]"])
    }

    @Test
    func `a calendar that is missing leaves out only what it knows`() throws {
        var scenario = try scenario()
        scenario.removeCalendar(Scenario.vacation)
        #expect(forms(scenario, week(day)).first == "5 – 11 Oct [37.5] h")
        // A commute stays certain, but a day without one could be off.
        #expect(forms(scenario, .day(day)) == ["Tue 6 Oct [On site] 7.5", "Tue 6 Oct 7.5"])
        #expect(forms(scenario, .day(day.advanced(by: -1))) == ["Mon 5 Oct [8.5]"])
        scenario.removeCalendar(Scenario.work)
        #expect(Set(forms(scenario, week(day))) == ["5 – 11 Oct"])
        #expect(forms(scenario, .day(day)).isEmpty)
        // So does what has not been read yet.
        #expect(Set(forms(try self.scenario(), week(Day(8, 10, 2_030)))) == ["7 – 13 Oct"])
    }

    @Test
    func `with a calendar on the strip a week says its hours in it`() throws {
        var scenario = try scenario()
        scenario.calendars.append(Self.training)
        scenario.add("Run", on: day, at(18)..<at(19, 30), in: Self.training)
        #expect(
            forms(scenario, week(day), with: Self.training)
                == ["5 – 11 Oct [Training 1.5]", "5 – 11 Oct [1.5]"]
        )
        #expect(
            forms(scenario, week(scenario.today), with: Self.training).last == "12 – 18 Oct [–]"
        )
        #expect(forms(scenario, week(day), with: "Gone") == ["5 – 11 Oct"])
    }

    @Test
    func `a day says where the work was done and its hours, then only these`() throws {
        var scenario = try scenario()
        #expect(forms(scenario, .day(day)) == ["Tue 6 Oct [On site] 7.5", "Tue 6 Oct 7.5"])
        #expect(
            forms(scenario, .day(day.advanced(by: -1)))
                == ["Mon 5 Oct [Home] 8.5", "Mon 5 Oct 8.5"]
        )
        // A commute alone makes a day on site.
        scenario.addCommute(on: Day(20, 10, 2_026))
        #expect(
            Set(forms(scenario, .day(Day(20, 10, 2_026)))) == ["Tue 20 Oct [On site]"]
        )
        #expect(forms(scenario, .day(Day(21, 10, 2_026))).isEmpty)
    }

    @Test
    func `a day off says its reason, and where this is too long only what kind it is`() throws {
        var scenario = try scenario()
        let long = "Day of a Reason with a Long Name"
        scenario.select(long, in: .holidays)
        scenario.addAllDay(long, on: day...day, in: Scenario.holidays)
        scenario.addAllDay("Vacation", on: Day(20, 10, 2_026)...Day(20, 10, 2_026))
        #expect(
            forms(scenario, .day(day)) == [
                "Tue 6 Oct [\(long)] 7.5", "Tue 6 Oct [\(long)]", "Tue 6 Oct [Holiday]",
            ]
        )
        #expect(Set(forms(scenario, .day(Day(20, 10, 2_026)))) == ["Tue 20 Oct [Vacation]"])
    }
}
