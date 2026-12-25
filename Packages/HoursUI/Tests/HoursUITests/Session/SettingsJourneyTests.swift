import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Which changes of the settings lead the strip", .timeLimit(.minutes(1)))
struct SettingsJourneyTests {
    @Test
    func `a holiday leads it to its week`() async throws {
        // The holiday lies three weeks before today, and only this year and the next one count.
        let test = try TestSession(on: Day(14, in: Month(10, of: 2_026)))
        await test.follow()
        let home = test.week
        guard case .titles(let page) = try test.ask(.titles(.holidays)) else {
            Issue.record("The titles of the holidays are not open.")
            return
        }
        test.set(try #require(page.choices.content?.first).change)
        test.clock.go(on: 1)
        #expect(test.week == home - 3)
    }

    @Test
    func `an answer to what the app proposes leads it as well`() async throws {
        let test = try TestSession(asFirstStart: ())
        await test.follow()
        let home = test.week
        _ = try test.ask(.targets)
        try test.press(test.targets().addition)
        test.clock.go(on: 0.9)
        #expect(test.session.desk.shown.isProposal && test.week != home)
    }

    @Test
    func `the goal lets it go home, and everything that is known is seen`() async throws {
        let test = try TestSession()
        try await test.addTarget()
        let home = test.week
        try await test.shorten()
        test.clock.go(on: 1)
        #expect(test.week == home + 3)
        try await test.shorten()
        test.clock.go(on: 0.1)
        test.set(.goal(nil))
        #expect(try test.figures().year.hours.behindActual == "/ 2,030.4")
        #expect(try test.figures().week.name.title == "This week")
        test.rest()
        #expect(test.week == home)
    }
}
