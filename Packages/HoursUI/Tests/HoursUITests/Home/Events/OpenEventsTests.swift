import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The events that are open")
struct OpenEventsTests {
    @Test
    func `they have their places at rest from the first frame on`() async throws {
        let test = try TestSession()
        await test.follow()
        #expect(
            test.session.events(of: try test.figures(), at: test.clock.now, isNamed: false) == nil
        )
        let calendar = try #require(try test.figures().others?.all.first)
        test.session.take(calendar.step)
        test.clock.go(on: 0.02)
        let (opening, now) = (try test.events(), test.eventGrid)
        #expect(now.space.height < opening.grid.space.height)
        test.rest()
        #expect(test.eventGrid == opening.grid)
        #expect(try test.events() == opening)
        #expect(
            opening.calendar == calendar.id
                && opening.period == Period(.week, containing: .wednesday)
        )
        test.finish(calendar.step)
        #expect(test.measures.events == 0)
    }

    @Test
    func `each week lets the list go to its first day, also when that stays the same`()
        async throws
    {
        // The last six matches of January fill the space, so it begins with the first of these.
        let test = try await TestSession.club(playing: [1, 2, 5, 6, 12, 13, 14], in: .month)
        test.finish(.visit(week: Weeks.number(of: .january(18))))
        let (third, first) = (try test.events(), try test.plan().first)
        test.finish(.visit(week: Weeks.number(of: .january(25))))
        #expect(try test.plan().first == first && first == .january(15))
        #expect(third.week == Period(.week, containing: .january(18)))
        #expect(try test.events().week == Period(.week, containing: .january(25)))
    }

    @Test
    func `a list scrolls only among the events of one calendar in one period`() {
        let (january, year) = (
            Period(.month, containing: .wednesday), Period(.year, containing: .wednesday),
        )
        let goal = { (calendar: String, period: Period, day: Int) in
            EventsGoal(
                calendar: CalendarID(calendar),
                period: period,
                week: Period(.week, containing: .january(day)),
                day: .january(day),
            )
        }
        let last = goal("Choir", january, 4)
        #expect(last.isBeside(goal("Choir", january, 11)))
        #expect(!last.isBeside(goal("Garden", january, 11)))
        #expect(!last.isBeside(goal("Choir", year, 11)))
    }
}
