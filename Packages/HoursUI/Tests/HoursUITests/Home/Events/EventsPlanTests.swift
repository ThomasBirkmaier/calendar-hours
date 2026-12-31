import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Which rows of the titles are seen at rest")
struct EventsPlanTests {
    /// Every other day of the rest of January 2027 and some more in February.
    private static let days = Array(stride(from: 2, through: 40, by: 2))

    @Test
    func `a list that has room counts each of its rows`() async throws {
        let test = try await TestSession.club(
            with: ["Training": [7, 8], "Party": [14]],
            in: .month,
        )
        #expect(try test.plan().counts == [1, 1, 1])
        // The events of an open title are rows as well.
        test.finish(title: "Training")
        #expect(try test.plan().counts == [1, 1, 1, 1, 1])
        let grid = try test.events().grid
        #expect(try grid.height(of: test.plan().counts) < grid.space.height)
    }

    @Test
    func `a longer list counts up to the first row that is not seen as a whole`() async throws {
        let test = try await TestSession.club(playing: Self.days, in: .year)
        let (plan, grid) = (try test.plan(), try test.events().grid)
        #expect(grid.height(of: plan.counts) > grid.space.height)
        // The events come at once, so only the title before them tells where the list is full.
        #expect(plan.counts.count == Self.days.count + 2)
        let titles = try await TestSession.club(
            with: Dictionary(uniqueKeysWithValues: Self.days.map { ("Trip \($0)", [$0]) }),
            in: .year,
        )
        let counts = try titles.plan().counts
        #expect(grid.height(of: counts) > grid.space.height)
        #expect(grid.height(of: counts.dropLast()) <= grid.space.height)
    }

    @Test
    func `the words for no events have a row`() async throws {
        let test = try await TestSession.club(playing: [], in: .week)
        test.finish(.move(1))
        #expect(try test.events().page.noEvents != nil)
        #expect(try test.plan().counts == [1])
    }

    @Test
    func `a name that stands above the list takes its lines from the space`() async throws {
        let test = try await TestSession.club(playing: Self.days, in: .week)
        let events = try test.events()
        #expect(events.name == nil)
        let named = OpenEvents(
            source: events.source,
            page: events.page,
            isNamed: true,
            grid: events.grid,
        )
        #expect(named.name == "Club of all who sing and play")
        let plan = EventsPlan(for: named, text: 1, TextWidths())
        #expect(plan.name == 1)
        let list = events.grid.list(of: plan.counts, below: plan.name)
        #expect(list.top == events.grid.space.top + events.grid.row)
    }

    @Test
    func `[SR-3c8e16507705/AK-kgwr] a name that the line shortens stands whole above`() async throws
    {
        let name = "Choir of the old town and its halls 1, 2"
        #expect(name.count == 40)
        let source = OfficeSource(clubs: 3)
        source.createClub(name, playingAt: TestClock(.wednesday, hour: 12).now)
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        test.session.adapt(
            to: Room(size: Size(width: 375, height: 667)),
            reducesMotion: false,
        )
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        let calendars = try #require(try test.figures().others).all
        test.finish(try #require(calendars.first { $0.name == name }).step)
        #expect(test.lineup(of: try test.figures())?.room != nil)
        let events = try test.events()
        #expect(events.name == name)
        // It takes as many lines as it needs, and the list begins below them.
        let plan = EventsPlan(for: events, text: 1, test.session.widths)
        #expect(plan.name > 0)
        let list = events.grid.list(of: plan.counts, below: plan.name)
        #expect(list.top > events.grid.space.top)
    }
}
