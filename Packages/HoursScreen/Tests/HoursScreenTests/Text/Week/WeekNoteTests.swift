import HoursCore
import Testing

@testable import HoursScreen

/// What stands below the line of the week.
struct WeekNoteTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    private var daysOff: [WeekPage.DaysOff] {
        if case .daysOff(let days) = scenario.week().note { days } else { [] }
    }

    private func days(_ days: ClosedRange<Int>) -> ClosedRange<Day> {
        monday.advanced(by: days.lowerBound)...monday.advanced(by: days.upperBound)
    }

    @Test
    mutating func `days off for the same reason stand together`() {
        scenario.addAllDay("Hiking", on: days(0...1))
        scenario.addAllDay("Hiking", on: days(3...3))
        scenario.addAllDay("Moving", on: days(4...4))
        #expect(daysOff.map(\.weekdays) == [[.monday, .tuesday, .thursday], [.friday]])
        #expect(daysOff.map(\.reason.title) == ["Hiking", "Moving"])
        #expect(daysOff.map(\.reason.kind) == ["Vacation", "Vacation"])
        #expect(
            daysOff.map(\.spoken) == [
                "Monday, Tuesday and Thursday: Vacation, Hiking", "Friday: Vacation, Moving",
            ]
        )
    }

    @Test(arguments: ["Vacation", " vacation ", "", " "])
    mutating func `a title that says no more than the kind stands alone`(title: String) {
        scenario.addAllDay(title, on: days(2...2))
        let kind = daysOff.first?.reason
        #expect(kind?.title.lowercased() == "vacation" && kind?.kind == nil)
        #expect(daysOff.first?.spoken.lowercased() == "wednesday: vacation")
    }

    @Test
    mutating func `a week off says why instead of that nothing is planned`() throws {
        try scenario.setTarget(36)
        scenario.addAllDay("Hiking", on: days(0...6))
        let week = scenario.week()
        #expect(daysOff.map(\.weekdays) == [Weekday.allCases.filter(\.isWorkingDay)])
        #expect(week.isEmpty && week.hours.behindActual == "/ 0")
    }

    @Test
    mutating func `a cause goes before the days off`() {
        scenario.addAllDay("Hiking", on: days(0...1))
        scenario.removeCalendar(Scenario.holidays)
        let cause = scenario.facts.cause.map(CauseText.init)
        #expect(cause?.title == "Calendar missing: Holidays")
        #expect(scenario.week().note == cause.map(WeekPage.Note.cause))
    }
}
