import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import Testing

@Suite("Invented calendars", .timeLimit(.minutes(1)))
struct InventedSourceTests {
    /// The four weeks before and after the invented today.
    private static let days = Day.wednesday.advanced(by: -28)...Day.wednesday.advanced(by: 28)

    private let source = InventedSource(today: .wednesday)

    @Test
    func `the same day gives the same snapshot`() async {
        let snapshot = await source.snapshot(of: [Self.days], clock: .current)
        let again = await InventedSource(today: .wednesday)
            .snapshot(of: [Self.days], clock: .current)
        #expect(!snapshot.events.isEmpty)
        #expect(snapshot == again)
    }

    @Test
    func `one calendar is white and one nearly black, which are hard to see`() async {
        let parts = await source.colors().values.map { $0.components?.prefix(3) ?? [] }
        #expect(parts.count > 2)
        #expect(parts.filter { $0.allSatisfy { $0 == 1 } }.count == 1)
        #expect(parts.filter { $0.allSatisfy { $0 < 0.08 } }.count == 1)
    }

    @Test
    func `the settings that fit lead to every number of the week`() async throws {
        let settings = try InventedSource.settings(today: .wednesday)
        let snapshot = await source.snapshot(of: [Period.week.days], clock: .current)
        let reading = Reading(snapshot, settings: settings)
        let summary = try #require(reading.evaluation?.summary(of: .week))
        #expect(reading.cause == nil)
        #expect(summary.actual == .seconds(135_000))
        #expect(summary.withCommute == .seconds(151_200))
        #expect(summary.target == .seconds(129_600))
        #expect(summary.attendance != nil)
        let others: [CalendarID: Duration] = [
            CalendarID("Training"): .seconds(22_500), CalendarID("Study"): .seconds(10_800),
            CalendarID("Errands"): .seconds(7_200), CalendarID("Family"): .seconds(5_400),
            CalendarID("Choir"): .seconds(5_400),
        ]
        #expect(summary.otherCalendars == others)
    }

    @Test
    func `the month of today has open days for the on-site goal`() async throws {
        let month = Month(10, of: 2_026)
        let today = Day(14, in: month)
        let settings = try InventedSource.settings(today: today)
        let snapshot = await InventedSource(today: today)
            .snapshot(of: [month.days], clock: .current)
        let reading = Reading(snapshot, settings: settings)
        let goal = try #require(settings.onSiteGoal)
        let remaining = reading.evaluation?
            .remainingDays(in: month, goal: goal, today: today)
        #expect(remaining == 1)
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
