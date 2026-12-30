import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Requirement: take calendar changes over into the display", .timeLimit(.minutes(1)))
struct CalendarChangesTests {
    /// How long a change may take until it is seen.
    private static let limit = Duration.seconds(5)

    private let office = OfficeSource()
    private let test: TestSession

    init() throws {
        test = try TestSession(source: office, OfficeSource.choose)
    }

    /// Shows a work event of an hour in this week.
    private func start() async {
        office.createEvent(at: test.clock.now, isReported: false)
        await test.follow { $0.model.reading != nil }
        await waitForHours("1")
    }

    /// Waits until the week view shows some hours.
    private func waitForHours(_ hours: String) async {
        await test.until { session in
            session.figures(at: session.restsFrom)?.week.hours.actual.content == hours
        }
    }

    /// Does something and returns how long it takes until the week view shows some hours.
    private func time(until hours: String, _ change: () -> Void) async -> Duration {
        let start = ContinuousClock.now
        change()
        await waitForHours(hours)
        return ContinuousClock.now - start
    }

    @Test
    func `[SR-7012b0699e83/AK-w3hf] [SR-7012b0699e83/AK-r6rf] a new event`() async throws {
        await start()
        let time = await time(until: "2") {
            office.createEvent(at: test.clock.now + 7_200, isReported: true)
        }
        #expect(time < Self.limit)
        let figures = try test.figures()
        #expect(figures.month.hours.actual.content == "2")
        #expect(figures.year.hours.actual.content == "2")
    }

    @Test
    func `[SR-7012b0699e83/AK-qqkj] an event that is deleted`() async {
        await start()
        let time = await time(until: "0") { office.changeEvents { _ in nil } }
        #expect(time < Self.limit)
    }

    @Test
    func `[SR-7012b0699e83/AK-wh80] an event that gets longer`() async {
        await start()
        let time = await time(until: "2") { office.changeEvents { $0 + 3_600 } }
        #expect(time < Self.limit)
    }

    @Test
    func `[SR-7012b0699e83/AK-cqtf] an event from before the app comes back`() async {
        await start()
        test.session.comes(toFront: false)
        office.createEvent(at: test.clock.now + 7_200, isReported: false)
        let time = await time(until: "2") { test.session.comes(toFront: true) }
        #expect(time < Self.limit)
    }
}
