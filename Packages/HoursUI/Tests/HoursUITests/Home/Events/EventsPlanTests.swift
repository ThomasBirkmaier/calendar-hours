import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where the list of the events of a calendar begins")
struct EventsPlanTests {
    /// Every other day of the rest of January 2027 and some more in February.
    private static let days = Array(stride(from: 2, through: 40, by: 2))

    @Test
    func `a list that has room begins with its first day, whatever week is read`() async throws {
        let test = try await TestSession.club(playing: [7, 8, 14], in: .month)
        #expect(try test.events().page.first == .january(13))
        test.session.take(.visit(week: Weeks.number(of: .january(27))))
        test.rest()
        let plan = try test.plan()
        #expect(try test.events().page.first == .january(27))
        #expect(plan.first == .january(13) && plan.counts == [1, 1, 1, 1])
        #expect(plan.rows == [.january(13): 0, .january(20): 1, .january(21): 2, .january(27): 3])
        // The list needs no more than its space, so it does not scroll.
        let grid = try test.events().grid
        #expect(abs(grid.height(of: plan.counts) + plan.rest - grid.space.height) < 0.001)
    }

    @Test
    func `a longer list begins with the week that is read`() async throws {
        let test = try await TestSession.club(playing: Self.days, in: .year)
        test.session.take(.visit(week: Weeks.number(of: .january(20))))
        test.rest()
        let plan = try test.plan()
        #expect(plan.first == .january(19))
        #expect(plan.rows[.january(19)] == 0 && plan.rows[.january(21)] == 1)
        let grid = try test.events().grid
        // It counts up to the first row that is not seen as a whole, and no further.
        #expect(grid.height(of: plan.counts) > grid.space.height)
        #expect(grid.height(of: plan.counts.dropLast()) <= grid.space.height)
    }

    @Test
    func `the last days fill the space, and the list can begin with the first of them`()
        async throws
    {
        let test = try await TestSession.club(playing: Self.days, in: .year)
        test.session.take(.visit(week: Weeks.number(of: .january(20)) + 20))
        test.rest()
        let (plan, events) = (try test.plan(), try test.events())
        let all = events.page.days.content ?? []
        #expect(events.page.first == all.last?.id)
        let shown = all.drop { $0.id != plan.first }
        #expect(shown.count > 1 && shown.count == plan.counts.count)
        let height = events.grid.height(of: plan.counts)
        #expect(height <= events.grid.space.height)
        #expect(height + events.grid.row > events.grid.space.height)
        #expect(abs(height + plan.rest - events.grid.space.height) < 0.001)
    }

    @Test
    func `a last day that is higher than the space stands at the top`() async throws {
        let title = String(repeating: "Everybody who sings and plays ", count: 30)
        let test = try await TestSession.club(playing: [1], in: .week, title)
        let plan = try test.plan()
        let height = try test.events().grid.height(of: plan.counts)
        #expect(try height > test.events().grid.space.height)
        test.session.take(.visit(week: Weeks.number(of: .january(20))))
        test.rest()
        #expect(plan.rest == 0 && plan.first == .january(13))
    }

    @Test
    func `the words for no events have a row`() async throws {
        let test = try await TestSession.club(playing: [], in: .week)
        test.finish(.move(1))
        #expect(try test.events().page.noEvents != nil)
        #expect(try test.plan().counts == [1] && test.plan().first == nil)
    }

    @Test
    func `a name that stands above the list takes its lines from the space`() async throws {
        let test = try await TestSession.club(playing: Self.days, in: .week)
        let events = try test.events()
        #expect(events.name == nil)
        let named = OpenEvents(
            calendar: events.calendar,
            period: events.period,
            week: events.week,
            page: events.page,
            isNamed: true,
            grid: events.grid,
        )
        #expect(named.name == "Club of all who sing and play")
        let plan = EventsPlan(for: named, text: 1, TextWidths())
        #expect(plan.name == 1)
        let list = events.grid.list(of: plan.counts, below: plan.name)
        #expect(list.top == events.grid.space.top + events.grid.row)
        let height = events.grid.height(of: plan.counts) + plan.rest
        #expect(abs(height - (events.grid.space.height - events.grid.row)) < 0.001)
    }
}
