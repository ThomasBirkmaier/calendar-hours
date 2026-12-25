import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The ways on which no hand leads the strip", .timeLimit(.minutes(1)))
struct JourneyTests {
    /// What the figures say in a frame.
    private struct Told: Equatable {
        let week: String
        let year: String?
    }

    private static let frame = 1.0 / 40

    private let test: TestSession

    init() throws {
        test = try TestSession()
    }

    /// Returns what the figures say now.
    private func told() throws -> Told {
        let figures = try test.figures()
        return Told(week: figures.week.name.title, year: figures.year.hours.behindActual)
    }

    /// Returns what the figures say one after another from now on, each once.
    private func tale(for seconds: Double) throws -> [Told] {
        var tale = [try told()]
        for _ in 0..<Int(seconds / Self.frame) {
            test.clock.go(on: Self.frame)
            let next = try told()
            if tale.last != next { tale.append(next) }
        }
        return tale
    }

    @Test
    func `the strip glides into the present week, of which the figures already tell`() async throws
    {
        await test.follow { $0.hasColumns }
        let (start, first) = (test.week, try told())
        #expect(test.session.isMoving && first.week == "This week" && first.year != nil)
        #expect(try tale(for: 2) == [first])
        #expect(test.week == start + 1)
    }

    @Test
    func `with less motion the strip is in the present week at once`() async {
        test.adapt(reducesMotion: true)
        await test.follow { $0.hasColumns }
        let start = test.week
        #expect(!test.session.isMoving && start == start.rounded())
        test.rest()
        #expect(test.week == start)
    }

    @Test
    func `the strip shows the week that a target changes, and all figures turn when it arrives`()
        async throws
    {
        try await test.addTarget()
        let home = test.week
        try await test.shorten()
        #expect(try test.targets().rows[1].hours.text == "39.9\u{202F}h")
        let (old, new) = ("/ 2,040", "/ 2,035.2")
        let tale = try tale(for: 1.4)
        #expect(test.week == home + 3)
        #expect(
            tale == [
                Told(week: "This week", year: old),
                Told(week: "Week 5", year: old),
                Told(week: "Week 5", year: new),
            ]
        )
        #expect(try self.tale(for: 3).last == Told(week: "This week", year: new))
        #expect(test.week == home)
    }

    @Test
    func `the digits of the figures that turn at the arrival roll`() async throws {
        try await test.addTarget()
        try await test.shorten()
        while test.session.screen.tellsOfLastFacts(at: test.clock.now) {
            test.clock.go(on: Self.frame)
        }
        #expect(test.session.rolls(at: test.clock.now))
    }

    @Test
    func `two changes on the way are seen together`() async throws {
        try await test.addTarget()
        try await test.shorten()
        let first = try tale(for: 0.2)
        try await test.shorten()
        let years = try (first + tale(for: 5)).map(\.year)
        #expect(Set(years) == ["/ 2,040", "/ 2,030.4"])
    }

    @Test
    func `a change after the arrival leaves the last one on show`() async throws {
        try await test.addTarget()
        try await test.shorten()
        test.clock.go(on: 1)
        try await test.shorten(0)
        #expect(try told() == Told(week: "Week 5", year: "/ 2,035.2"))
    }

    @Test
    func `figures that no longer count go at once, also on the way`() async throws {
        try await test.addTarget()
        try await test.shorten()
        test.clock.go(on: 0.02)
        #expect(try told().year == "/ 2,040")
        #expect(test.hoursOfMonths.first == "83")
        test.clock.travel(to: try #require(TimeZone(secondsFromGMT: 9 * 3_600)))
        test.session.model.refresh()
        let moment = test.session.model.moment
        await test.until { $0.news.moment == moment }
        #expect(try told().year == nil)
        #expect(test.hoursOfMonths.isEmpty)
    }

    @Test
    func `behind the settings of the first start the days grow from their line`() async throws {
        let fresh = try TestSession(asFirstStart: ())
        await fresh.follow { $0.hasColumns }
        let home = fresh.week
        #expect(fresh.heightOfDays == 0)
        fresh.clock.go(on: 0.02)
        let first = fresh.heightOfDays
        fresh.clock.go(on: 0.1)
        #expect(first > 0 && fresh.heightOfDays > 2 * first)
        #expect(fresh.week == home)
    }
}
