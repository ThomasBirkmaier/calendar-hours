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
        test.session.renewWidgets = renewals.add
    }

    @Test
    func `[SR-541399e1b16e/AK-zjms] an event is created while the app is in front`() async {
        await test.follow { $0.model.reading != nil }
        await renewals.reach(1)
        #expect(renewals.count == 1)
        office.createEvent(at: test.clock.now, isReported: true)
        await renewals.reach(2)
        await test.until { _ in hours == "1" }
    }

    @Test
    func `[SR-541399e1b16e/AK-pk3p] the app opens after an event was created`() async {
        await test.follow { $0.model.reading != nil }
        await renewals.reach(1)
        test.session.comes(toFront: false)
        #expect(renewals.count == 2)
        office.createEvent(at: test.clock.now, isReported: false)
        test.session.comes(toFront: true)
        await renewals.reach(3)
        await test.until { _ in hours == "1" }
    }

    @Test
    func `[SR-541399e1b16e/AK-gqq2] the user sets a weekly target`() async throws {
        await test.follow { $0.model.reading != nil }
        await renewals.reach(1)
        let before = test.session.desk.store.document
        guard case .targets(let page) = try test.ask(.targets) else {
            Issue.record("The question for the targets is not open.")
            return
        }
        try test.press(page.addition)
        await renewals.reach(2)
        #expect(test.session.desk.store.document != before)
    }
}
