import Foundation
import HoursCore
import HoursDevice
import Testing

@Suite("Invented calendars", .timeLimit(.minutes(1)))
struct InventedSourceTests {
    /// The four weeks before and after the invented today.
    private static let days = Day.wednesday.advanced(by: -28)...Day.wednesday.advanced(by: 28)

    private let source = InventedSource(today: .wednesday)

    /// Returns the first days of the all-day events around a day that is today.
    private static func daysOff(around today: Day) async -> [Day] {
        await InventedSource(today: today)
            .snapshot(of: [today.advanced(by: -28)...today.advanced(by: 28)], clock: .current)
            .events
            .compactMap { event in
                if case .allDay(let days) = event.time { days.lowerBound } else { nil }
            }
    }

    @Test
    func `the same day gives the same snapshot`() async {
        let snapshot = await source.snapshot(of: [Self.days], clock: .current)
        let again = await InventedSource(today: .wednesday)
            .snapshot(of: [Self.days], clock: .current)
        #expect(!snapshot.events.isEmpty)
        #expect(snapshot == again)
    }

    @Test
    func `the days off move with today`() async {
        let weeks = 4 * 7
        let later = Day.wednesday.advanced(by: weeks)
        let daysOff = await Self.daysOff(around: .wednesday)
        #expect(!daysOff.isEmpty)
        #expect(await Self.daysOff(around: later) == daysOff.map { $0.advanced(by: weeks) })
    }

    @Test
    func `the titles are neutral`() async {
        let snapshot = await source.snapshot(of: [Self.days], clock: .current)
        let titles = Set(snapshot.events.map(\.title.text))
        #expect(
            titles == [
                "Project work", "Review", "Train", "Running", "Course", "Rehearsal", "Garden",
                "Vacation", "Public holiday",
            ]
        )
    }

    @Test
    func `the settings that fit lead to every number of the week`() async throws {
        let settings = try InventedSource.settings(today: .wednesday)
        let snapshot = await source.snapshot(of: [Period.week.days], clock: .current)
        let reading = Reading(snapshot, settings: settings)
        let summary = try #require(reading.evaluation?.summary(of: .week))
        #expect(reading.cause == nil)
        #expect(summary.actual == .seconds(148_500))
        #expect(summary.withCommute == .seconds(164_700))
        #expect(summary.target == .seconds(144_000))
        #expect(summary.attendance != nil)
        let others: [CalendarID: Duration] = [
            CalendarID("Training"): .seconds(12_600), CalendarID("Study"): .seconds(10_800),
            CalendarID("Choir"): .seconds(7_200), CalendarID("Garden"): .seconds(5_400),
        ]
        #expect(summary.otherCalendars == others)
    }

    @Test
    func `the month of today has open days for the on-site goal`() async throws {
        let settings = try InventedSource.settings(today: .wednesday)
        let month = Month.january2027
        let snapshot = await source.snapshot(of: [month.days], clock: .current)
        let reading = Reading(snapshot, settings: settings)
        let goal = try #require(settings.onSiteGoal)
        let remaining = reading.evaluation?
            .remainingDays(in: month, goal: goal, today: .wednesday)
        #expect(try #require(remaining) > 0)
    }

    @Test
    func `a choice of the user replaces an invented one`() throws {
        var settings = try InventedSource.settings(today: .wednesday)
        settings.removeOnSiteGoal(at: Date(timeIntervalSinceReferenceDate: 0))
        #expect(settings.onSiteGoal == nil)
        let invented = try InventedSource.settings(today: .wednesday)
        #expect(settings.merged(with: invented).onSiteGoal == nil)
    }

    @Test(arguments: [CalendarAccess.granted, .denied])
    func `an undecided access takes the answer and says so`(answer: CalendarAccess) async {
        let asked = InventedSource(today: .monday, access: .undecided, answer: answer)
        #expect(await asked.snapshot(of: [Self.days], clock: .current).calendars.isEmpty)

        var changes = asked.changes().makeAsyncIterator()
        await changes.next()
        #expect(await asked.requestAccess() == answer)
        await changes.next()
        #expect(asked.access == answer)
        let snapshot = await asked.snapshot(of: [Self.days], clock: .current)
        #expect(snapshot.access == answer)
        #expect(snapshot.calendars.isEmpty == (answer == .denied))
    }

    @Test
    func `a denied access stays denied`() async {
        let asked = InventedSource(today: .monday, access: .denied)
        #expect(await asked.requestAccess() == .denied)
    }
}
