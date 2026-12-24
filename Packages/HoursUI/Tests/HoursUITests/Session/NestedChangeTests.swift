import HoursScreen
import Testing

@testable import HoursUI

/// A new value can make SwiftUI update its views at once, and their actions change the session.
@MainActor
@Suite("Changes in the middle of a change", .timeLimit(.minutes(1)))
struct NestedChangeTests {
    private let test: TestSession
    /// The week of today.
    private let start: Double

    init() throws {
        test = try TestSession()
        start = test.week
    }

    @Test
    func `a movement that comes while the screen changes counts too`() {
        test.session.scroll(.touched(0))
        test.beforeChange(of: { $0.screen }, act: { $0.scroll(.moved(140)) })
        test.session.scroll(.moved(28))
        #expect(test.week == start + 2.5)
    }

    @Test
    func `a finger that comes down as the strip begins to run stops it`() {
        test.beforeChange(of: { $0.isMoving }, act: { $0.scroll(.touched(0)) })
        test.session.take(.move(1))
        #expect(!test.session.isMoving)
        test.clock.go(on: 0.1)
        #expect(test.week == start)
    }

    @Test
    func `a step that comes as everything rests is still drawn`() async {
        test.session.take(.move(1))
        test.rest()
        test.beforeChange(of: { $0.isMoving }, act: { $0.take(.move(1)) })
        let wait = Task { await test.session.waitForRest() }
        await test.until { $0.screen.place.day > .january(24) }
        #expect(test.session.isMoving)
        test.rest()
        #expect(test.week == start + 2)
        wait.cancel()
    }
}
