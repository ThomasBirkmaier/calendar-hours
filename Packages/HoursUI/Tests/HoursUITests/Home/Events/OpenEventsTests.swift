import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The titles that are open")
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
        let week = Period(.week, containing: .wednesday)
        #expect(opening.source == EventsSource(calendar: calendar.id, period: week))
        test.finish(calendar.step)
        #expect(test.measures.events == 0)
    }

    @Test
    func `a tap opens a title, and the only one is open without it`() async throws {
        let test = try await TestSession.club(with: ["Training": [1, 2]], in: .week)
        #expect(try test.titles().map(\.name) == ["Training", "Match"])
        #expect(try test.events().openTitle == nil)
        test.finish(title: "Match")
        #expect(try test.events().openTitle == EventTitle("Match"))
        test.finish(title: "Training")
        #expect(try test.titles().map(\.isOpen) == [true, false])
        test.finish(title: "Training")
        #expect(try test.events().openTitle == nil)
        let sole = try await TestSession.club(playing: [1], in: .week)
        #expect(try sole.titles().map(\.isOpen) == [true])
        #expect(try sole.events().openTitle == nil)
    }

    @Test
    func `the list goes only as far as needed to show a title with its events`() async throws {
        let more = Dictionary(uniqueKeysWithValues: (1...7).map { ("Trip \($0)", [$0]) })
        let events = ["Dinner": Array(1...3), "Training": Array(0...12)]
        let test = try await TestSession.club(
            with: more.merging(events) { first, _ in first },
            in: .month,
        )
        let names = try test.titles().map(\.name)
        let place = try #require(names.firstIndex(of: "Dinner"))
        let grid = try test.events().grid
        let (row, room) = (grid.row, grid.whole)
        let rest = grid.height(of: Array(repeating: 1, count: names.count)) - room
        // Opens or closes a title in a list that has been scrolled.
        func offset(of title: String, from offset: Double) throws -> Double {
            let last = try test.events().openTitle
            let below = Double(try test.titles().first { $0.id == last }?.count ?? 0) * row
            test.finish(title: title)
            let now = try test.events()
            let reach = now.reach(
                from: ScrollReach(offset: offset, rest: rest + below - offset),
                after: last,
            )
            return now.offset(in: reach, below: 0) { _ in 1 }
        }
        // The first one has more events than fit, so its title goes to the top.
        #expect(names.first == "Training" && place == 1)
        #expect(try offset(of: "Training", from: 50) == 0)
        #expect(try abs(offset(of: "Trip 7", from: 0) - (rest + row)) < 0.001)
        // Nothing moves when all of it is seen already.
        #expect(try offset(of: "Dinner", from: 10) == 10)
        // The end of the list never lies above the end of its space.
        #expect(try abs(offset(of: "Dinner", from: rest + 3 * row) - rest) < 0.001)
    }
}
