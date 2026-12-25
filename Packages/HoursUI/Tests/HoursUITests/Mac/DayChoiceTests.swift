import CoreGraphics
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The day that the keys of a Mac reach")
struct DayChoiceTests {
    /// Returns the weekday of the row that the keys have reached.
    private func weekday(_ choice: DayChoice, _ rows: [DayPlace]) -> Weekday? {
        choice.row(in: rows, today: .wednesday)?.id.weekday
    }

    @Test
    func `the keys begin at today, go one row each, and stay at the ends`() async throws {
        let test = try await TestSession.office(["Review"], daysLater: 0)
        let rows = test.session.seenDays(text: 1, density: 3)
        var choice = DayChoice()
        func go(_ count: Int) throws -> Weekday? {
            choice.go(
                count,
                from: try #require(choice.row(in: rows, today: .wednesday)),
                in: rows,
            )
            return weekday(choice, rows)
        }
        #expect(rows.count == 5 && weekday(choice, rows) == .wednesday)
        #expect(try go(1) == .thursday)
        #expect(try go(1) == .friday)
        #expect(try go(1) == .friday)
        for _ in 1...5 { _ = try go(-1) }
        #expect(weekday(choice, rows) == .monday)
        #expect(choice.row(in: [], today: .wednesday) == nil)
    }

    @Test
    func `the weekday stays in another week, which has no today`() async throws {
        let test = try await TestSession.office(["Review"], daysLater: 0)
        test.finish(.move(1))
        let rows = test.session.seenDays(text: 1, density: 3)
        var choice = DayChoice()
        #expect(rows.count == 5 && rows.allSatisfy { $0.id > .wednesday })
        #expect(weekday(choice, rows) == .monday)
        choice.follow(Day.wednesday.advanced(by: 1))
        #expect(weekday(choice, rows) == .thursday)
        choice.follow(nil)
        #expect(weekday(choice, rows) == .thursday)
    }

    @Test
    func `while the strip runs, the rows of the week to come take the keys`() async throws {
        let test = try await TestSession.office(["Review"], daysLater: 0)
        test.session.take(.move(1))
        #expect(test.session.isMoving)
        let rows = test.session.seenDays(text: 1, density: 3)
        #expect(rows.count == 5 && rows.allSatisfy { $0.id > .wednesday })
    }

    @Test
    func `the rows below the sheet of a day take no keys, and a closed week has none`() async throws
    {
        let test = try await TestSession.office(["Review", "Workshop", "Call"], daysLater: 0)
        try test.touch(.wednesday)
        let rows = test.session.seenDays(text: 1, density: 3)
        let sheet = try #require(try test.openDay())
        #expect(rows.count < 5 && rows.allSatisfy { !sheet.hides($0) })
        #expect(weekday(DayChoice(), rows) == .wednesday)
        test.finish(.back)
        test.finish(.tap(.hours(.month)))
        #expect(test.session.seenDays(text: 1, density: 3).isEmpty)
    }
}
