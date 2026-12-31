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
        #expect(opening.source == EventsSource(calendar: calendar.id.calendar, period: week))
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
}
