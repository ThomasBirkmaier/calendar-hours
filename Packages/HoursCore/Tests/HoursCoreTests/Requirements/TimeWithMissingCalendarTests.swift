import HoursCore
import Testing

@Suite("Show the time with the commute while a calendar is missing")
struct TimeWithMissingCalendarTests {
    /// What is left of the figures without some calendars.
    struct Rest: CustomTestStringConvertible, Sendable {
        let missing: [CalendarID]
        var actual: String? = "8"
        var target: String?
        var difference: String?
        var withCommute: String?
        var monday: DayRecord.Attendance?

        var testDescription: String {
            missing.map(\.rawValue).joined(separator: ", ")
        }
    }

    private static let commutes = [Scenario.commute, Scenario.secondCommute]

    private var scenario = Scenario()

    private var week: ShownFigures {
        get throws { try scenario.shows(.week, of: .monday) }
    }

    /// Fills a Monday with work and with a way in each of two commute calendars.
    init() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.assign(.commute, to: Scenario.commute)
        scenario.addCalendar(Scenario.secondCommute, as: .commute)
        scenario.add("Project", on: .monday, at(8)..<at(12))
        scenario.add("Project", on: .monday, at(13)..<at(17))
        scenario.add("Train", on: .monday, at(7, 15)..<at(8), in: Scenario.commute)
        scenario.add("Car", on: .monday, at(17)..<at(17, 45), in: Scenario.secondCommute)
    }

    @Test(arguments: [
        Rest(missing: [], target: "40", difference: "−32", withCommute: "9.5", monday: .onSite),
        Rest(missing: commutes, target: "40", difference: "−32"),
        Rest(missing: [commutes[1]], target: "40", difference: "−32", monday: .onSite),
        Rest(missing: [Scenario.vacation], withCommute: "9.5", monday: .onSite),
        Rest(missing: [Scenario.holidays], withCommute: "9.5", monday: .onSite),
        Rest(missing: [Scenario.vacation] + commutes),
        Rest(missing: [Scenario.work], actual: nil),
    ])
    mutating func `[SR-ffd7e36d99bb/AK-rsjr] only figures that are certain stay`(
        rest: Rest
    ) throws {
        for calendar in rest.missing { scenario.removeCalendar(calendar) }
        let missing = Set(rest.missing.map(\.rawValue))
        #expect(Set(scenario.assignment.missing.keys.map(\.title)) == missing)
        #expect(try week.actual == rest.actual)
        #expect(try week.target == rest.target)
        #expect(try week.difference == rest.difference)
        #expect(try week.withCommute == rest.withCommute)
        #expect(try week.attendance == (missing.isEmpty ? "100" : nil))
        let days = scenario.evaluation(of: .monday ... .monday)
        #expect(days.record(of: .monday)?.attendance == rest.monday)
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-knxf] a missing vacation calendar takes nothing of it`()
        throws
    {
        scenario.events = []
        scenario.add("Project", on: .monday, at(8)..<at(12))
        scenario.addCommute(on: [.monday])
        scenario.removeCalendar(Scenario.vacation)
        #expect(try week.withCommute == "5")
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-pp5s] without a commute calendar nothing speaks of it`()
        throws
    {
        for calendar in Self.commutes { scenario.assign(nil, to: calendar) }
        #expect(scenario.assignment.missing.isEmpty)
        #expect(try week.actual == "8")
        #expect(try week.target == "40")
        #expect(try week.difference == "−32")
        #expect(try week.withCommute == nil)
        #expect(try week.attendance == nil)
    }
}
