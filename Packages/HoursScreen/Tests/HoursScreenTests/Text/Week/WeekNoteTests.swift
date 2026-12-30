import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What stands below the line of the week.
struct WeekNoteTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    private var daysOff: [WeekPage.DaysOff] { scenario.week().daysOff }

    private func days(_ days: ClosedRange<Int>) -> ClosedRange<Day> {
        monday.advanced(by: days.lowerBound)...monday.advanced(by: days.upperBound)
    }

    @Test
    mutating func `[SR-7f2993126831/AK-tcc5] days off for the same reason stand together`() {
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

    @Test
    mutating func `the same reason can stand twice in a week`() {
        scenario.addAllDay("Hiking", on: days(0...2))
        scenario.addAllDay("Sick", on: days(1...1), in: Scenario.work)
        #expect(daysOff.map(\.reason.title) == ["Hiking", "Sick", "Hiking"])
        #expect(daysOff.map(\.id) == [[.monday], [.tuesday], [.wednesday]])
    }

    @Test(arguments: ["Vacation", " vacation ", "", " "])
    mutating func `[SR-9ff76a83f7a6/AK-tn6t] a title that says no more than the kind stands alone`(
        title: String
    ) {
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
        #expect(week.hours.text == "Off")
    }

    @Test
    mutating func `where the reasons do not all fit the others are counted`() throws {
        scenario.addAllDay("Hiking", on: days(0...0))
        scenario.addAllDay("Moving", on: days(1...1))
        scenario.addAllDay("Fishing", on: days(3...4))
        guard case .daysOff(let lines) = scenario.week().note else { throw CancellationError() }
        #expect(lines.map(\.daysOff.count) == [3, 2, 1])
        #expect(lines.last?.daysOff.first?.reason.title == "Hiking")
        #expect(lines.map(\.rest?.text) == [nil, "+1", "+2"])
        let words = ["1 more reason for days off", "2 more reasons for days off"]
        #expect(lines.compactMap(\.rest?.spoken) == words)
        #expect(lines.last?.rest?.step == .tap(.hours(.week)))
    }

    @Test
    mutating func `the settings have no room for a note`() {
        #expect(scenario.week().note != nil && scenario.week(beside: .settings(nil)).note == nil)
        scenario.removeCalendar(Scenario.holidays)
        #expect(scenario.week(beside: .settings(.goal)).note == nil)
    }

    @Test(arguments: [nil, .hours(.month), .hours(.week)] as [Place.Open?])
    func `[SR-7f2993126831/AK-n4vm] an empty week says so whether it is open or not`(
        open: Place.Open?
    ) {
        #expect(scenario.week(beside: open).note == .empty("Nothing recorded"))
    }

    @Test
    mutating func `the days of an opened week say themselves why they are off`() {
        scenario.addAllDay("Hiking", on: days(0...1))
        #expect(scenario.week(beside: .attendance(.week)).daysOff.count == 1)
        #expect(scenario.week(beside: .hours(.week)).note == nil)
    }

    @Test(arguments: [.hours(.week), .settings(nil)] as [Place.Open])
    mutating func `a note stays as long as the picture shows something of it`(open: Place.Open) {
        scenario.addAllDay("Hiking", on: days(0...1))
        let facts = scenario.facts
        var screen = Screen.on(scenario.today)
        screen.take(.tap(open), at: scenario.time)
        let week = Period(.week, containing: scenario.today)
        for step in 0...100 {
            let time = scenario.time + Double(step) / 100
            let state = OpenState(of: screen, at: time, facts)
            let pose = screen.pose(at: time)
            let isSeen = pose.opening < 0.06 && pose.settings < 0.14
            #expect((WeekPage.Note(week, state, facts, .british) != nil) == isSeen)
        }
    }

    @Test(arguments: [nil, .hours(.week)] as [Place.Open?])
    mutating func `a cause goes before the days off`(open: Place.Open?) {
        scenario.addAllDay("Hiking", on: days(0...1))
        scenario.removeCalendar(Scenario.holidays)
        let cause = scenario.facts.cause.map(CauseText.init)
        #expect(cause?.title == "Holiday calendar missing")
        #expect(scenario.week(beside: open).note == cause.map(WeekPage.Note.cause))
    }
}
