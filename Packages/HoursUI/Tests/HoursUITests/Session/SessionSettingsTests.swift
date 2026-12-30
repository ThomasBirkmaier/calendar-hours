import Foundation
import HoursCore
import HoursDevice
import Testing

@testable import HoursScreen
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

    @Test
    func `[SR-44038ea7c1e2/AK-xn7x] a change that is stored takes the notice away`() async throws {
        await test.follow()
        // No page offers such a target, so nothing can store it.
        let change = TargetChange(target: .seconds(1), month: Month(4, of: 2_027))
        test.set(.target(change))
        #expect(try test.figures().notices == [.notStored])
        test.set(.goal(OnSiteGoal(percent: 70)))
        #expect(try test.figures().notices.isEmpty)
    }

    @Test
    func `[SR-076b2c2da5c4/AK-vd0y] a month follows a target of another device`() async throws {
        await test.follow()
        test.finish(.tap(.hours(.month)))
        test.finish(.move(3))
        await test.until { $0.figures(at: $0.restsFrom)?.month.hours.target.content == "176" }
        let arrival = ContinuousClock.now
        let account = try #require(test.places.last)
        try SettingsStore(device: InventedStorage(), account: account)
            .change { settings in
                try settings.setTarget(.seconds(32 * 3_600), from: Month(4, of: 2_027), at: .now)
            }
        try test.session.desk.store.exchange()
        await test.until { $0.figures(at: $0.restsFrom)?.month.hours.target.content == "140.8" }
        #expect(ContinuousClock.now - arrival < .seconds(5))
    }
}
