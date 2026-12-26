import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The deletion of all settings in a session", .timeLimit(.minutes(1)))
struct SessionDeletionTests {
    private let test: TestSession

    init() throws {
        test = try TestSession()
    }

    /// Returns whether the settings are closed and the week asks for the work calendar.
    private static func asksForWork(_ session: Session) -> Bool {
        guard let figures = session.figures(at: session.restsFrom), figures.opened == nil,
            case .cause(let cause) = figures.week.note
        else { return false }
        return cause.title == "Which calendar is for work?"
    }

    /// Returns whether the name of the work calendar is stored on this device or in iCloud.
    private static func storesWork(_ test: TestSession) -> Bool {
        test.places.contains { place in
            guard let stored = place.object(forKey: "settings") as? Data else { return false }
            return String(bytes: stored, encoding: .utf8)?.contains("Work") ?? true
        }
    }

    /// Deletes all settings on another device and lets this one hear of it, as iCloud does.
    private static func deleteElsewhere(_ test: TestSession) throws {
        let account = try #require(test.places.last)
        let other = SettingsStore(device: InventedStorage(), account: account)
        try other.change { $0.deleteAll(at: .now) }
        try test.session.desk.store.exchange()
    }

    /// Opens the question for the goal and returns it.
    private func goal() throws -> GoalPage {
        guard case .goal(let page) = try test.ask(.goal) else {
            Issue.record("The goal is not open.")
            throw CancellationError()
        }
        return page
    }

    @Test
    func `[SR-e78ff9773c85/AK-ncn0] the words only ask, and nothing is deleted before the answer`()
        async throws
    {
        await test.follow()
        test.finish(.tap(.settings(nil)))
        let last = test.session.desk.store.document
        try test.press(try #require(test.page?.links.last))
        #expect(test.session.asksForDeletion)
        // “Cancel” only takes the question away.
        test.session.asksForDeletion = false
        #expect(test.session.desk.store.document == last && !last.assignedCalendars.isEmpty)
        #expect(test.page != nil)
    }

    @Test
    func `[SR-e78ff9773c85/AK-bh7q] the settings close, and no calendar is stored any more`()
        async throws
    {
        await test.follow()
        _ = try test.ask(.calendars(.work))
        #expect(Self.storesWork(test))
        test.session.deleteSettings()
        #expect(test.session.desk.changes == 1)
        await test.until(Self.asksForWork)
        #expect(!Self.storesWork(test) && test.session.desk.store.document.isEmpty)
        #expect(!test.session.desk.shown.isProposal && test.session.model.proposal == nil)
    }

    @Test
    func `the settings then open as at the first start, and still nothing is set`() async {
        await test.follow()
        test.session.deleteSettings()
        await test.until(Self.asksForWork)
        test.finish(.tap(.settings(nil)))
        #expect(test.page?.introduction != nil)
        #expect(test.session.desk.shown.isProposal && !Self.storesWork(test))
    }

    @Test
    func `the answers of a first start are forgotten`() async throws {
        let first = try TestSession(asFirstStart: ())
        await first.follow { $0.figures(at: $0.restsFrom)?.year.hours.actual.content != nil }
        first.rest()
        let proposed = first.session.desk.shown.document.onSiteGoal
        first.set(.goal(OnSiteGoal(percent: 70)))
        #expect(first.session.desk.shown.document.onSiteGoal != proposed)
        first.session.deleteSettings()
        first.rest()
        #expect(first.page == nil)
        first.finish(.tap(.settings(nil)))
        #expect(first.session.desk.shown.document.onSiteGoal == proposed)
    }

    @Test
    func `[SR-6f1a4c75d110/AK-fc1n] one that arrives closes the settings with their question`()
        async throws
    {
        await test.follow()
        _ = try test.ask(.calendars(.vacation))
        test.session.asksForDeletion = true
        let arrival = ContinuousClock.now
        try Self.deleteElsewhere(test)
        await test.until(Self.asksForWork)
        #expect(ContinuousClock.now - arrival < .seconds(5))
        #expect(test.session.screen.place.open == nil && !test.session.desk.shown.isProposal)
        #expect(!test.session.asksForDeletion)
    }

    @Test
    func `one that arrives during a first start closes nothing and keeps the answers`()
        async throws
    {
        let first = try TestSession(asFirstStart: ())
        await first.follow { $0.figures(at: $0.restsFrom)?.year.hours.actual.content != nil }
        first.rest()
        first.set(.goal(OnSiteGoal(percent: 70)))
        try Self.deleteElsewhere(first)
        first.session.showSettings()
        #expect(first.page?.introduction != nil)
        #expect(first.session.desk.shown.document.onSiteGoal == OnSiteGoal(percent: 70))
    }

    @Test(arguments: [true, false])
    func `a goal that was switched off before does not come back`(isHere: Bool) async throws {
        await test.follow()
        test.set(.goal(OnSiteGoal(percent: 70)))
        test.set(.goal(nil))
        #expect(try goal().toggle.tap == .change(.goal(OnSiteGoal(percent: 70))))
        if isHere {
            test.session.deleteSettings()
        } else {
            try Self.deleteElsewhere(test)
        }
        await test.until(Self.asksForWork)
        test.finish(.tap(.settings(nil)))
        #expect(try goal().toggle.tap == .change(.goal(OnSiteGoal(percent: 60))))
    }

    @Test
    func `[SR-e78ff9773c85/AK-n8wh] without access they can be deleted once`() throws {
        let denied = try TestSession(access: .denied)
        let words = try #require(denied.session.missingAccess?.links.last)
        #expect(words.tap == .deletionQuestion)
        try denied.press(words)
        #expect(denied.session.asksForDeletion)
        #expect(Self.storesWork(denied))
        denied.session.deleteSettings()
        #expect(!Self.storesWork(denied))
        #expect(denied.session.missingAccess?.links.map(\.tap) == [.privacyPolicy])
    }
}
