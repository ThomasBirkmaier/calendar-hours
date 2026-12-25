import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Changes of the settings in a session", .timeLimit(.minutes(1)))
struct SessionSettingsTests {
    private let test: TestSession

    init() throws {
        test = try TestSession()
    }

    @Test
    func `a change is on show and stored at once, and the figures follow`() async throws {
        await test.follow()
        _ = try test.ask(.targets)
        let before = test.session.figures(at: test.clock.now)?.year.hours.behindActual
        try test.press(test.targets().rows[0].hours.less)
        #expect(try test.targets().rows[0].hours.text == "39.9\u{202F}h")
        #expect(test.session.desk.store.document == test.session.desk.shown.document)
        await test.until { $0.figures(at: $0.restsFrom)?.year.hours.behindActual != before }
    }

    @Test
    func `each change is felt, whatever comes of it`() async throws {
        await test.follow()
        _ = try test.ask(.targets)
        #expect(test.session.desk.changes == 0)
        try test.press(test.targets().addition)
        #expect(test.session.desk.changes == 1)
    }

    @Test
    func `a target that is taken away can come back for five seconds`() async throws {
        await test.follow()
        _ = try test.ask(.targets)
        try test.press(test.targets().addition)
        try test.press(try #require(test.targets().rows.last?.removal))
        #expect(try test.targets().addition.text == "Undo")
        test.clock.go(on: 5)
        await test.session.waitForUndo()
        #expect(try test.targets().addition.text == "Add a change")
    }

    @Test
    func `what the settings say changes with a setting of another device`() async throws {
        await test.follow()
        guard case .goal(let page) = try test.ask(.goal) else {
            Issue.record("The goal is not open.")
            return
        }
        #expect(page.goal != nil)
        try test.session.desk.store.change { $0.removeOnSiteGoal(at: .now) }
        await test.until { session in
            guard case .settings(let shown) = session.figures(at: session.restsFrom)?.opened,
                case .goal(let goal) = shown.question
            else { return false }
            return goal.goal == nil
        }
    }
}
