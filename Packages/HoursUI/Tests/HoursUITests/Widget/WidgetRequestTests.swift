import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Requirement: request a refresh of the widgets", .timeLimit(.minutes(1)))
struct WidgetRequestTests {
    private let office = OfficeSource()
    private let test: TestSession
    private let renewals = Renewals()

    /// The hours of this week, as soon as they are known.
    private var hours: String? {
        test.session.figures(at: test.clock.now)?.week.hours.actual.content
    }

    init() throws {
        test = try TestSession(source: office, OfficeSource.choose)
        let (counter, model) = (renewals, test.session.model)
        test.session.renewWidgets = { counter.add(after: model.changes) }
    }

    /// Reads the calendars and waits until everything that belongs to the start is over.
    private func start() async {
        await test.follow { $0.model.reading != nil }
        // The app comes to the front, and both signals of the clock say that they listen.
        await renewals.reach(changes: 3)
        #expect(test.session.model.changes == 3)
    }

    @Test
    func `[SR-541399e1b16e/AK-zjms] an event is created while the app is in front`() async {
        await start()
        office.createEvent(at: test.clock.now, isReported: true)
        await renewals.reach(changes: 4)
        await test.until { _ in hours == "1" }
        #expect(test.session.model.changes == 4)
    }

    @Test
    func `[SR-541399e1b16e/AK-pk3p] the app opens after an event was created`() async {
        await start()
        let before = renewals.count
        test.session.comes(toFront: false)
        #expect(renewals.count == before + (AppFront.stopsBehind ? 1 : 0))
        office.createEvent(at: test.clock.now, isReported: false)
        test.session.comes(toFront: true)
        await renewals.reach(changes: 4)
        await test.until { _ in hours == "1" }
    }

    @Test
    func `[SR-541399e1b16e/AK-gqq2] the user sets a weekly target`() async throws {
        await start()
        let before = (test.session.desk.store.document, renewals.count)
        guard case .targets(let page) = try test.ask(.targets) else {
            Issue.record("The question for the targets is not open.")
            return
        }
        try test.press(page.addition)
        await renewals.reach(before.1 + 1)
        #expect(test.session.desk.store.document != before.0)
    }
}
