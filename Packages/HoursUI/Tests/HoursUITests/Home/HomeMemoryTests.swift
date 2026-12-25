import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What fades after something has opened in its place")
struct HomeMemoryTests {
    @Test
    func `the other calendars and the words of an empty week are kept`() async throws {
        let test = try TestSession()
        await test.follow()
        // Nothing is planned yet in the week after next.
        test.finish(.move(1))
        var memory = HomeMemory()
        let rest = try test.figures()
        let note = try #require(rest.week.note)
        memory.keep(rest)
        #expect(memory.note(of: rest.week, opening: 0) == note)

        test.finish(.tap(.hours(.week)))
        let open = try test.figures()
        #expect(open.others == nil && open.week.note == nil)
        memory.keep(open)
        #expect(memory.others == rest.others)
        #expect(memory.note(of: open.week, opening: 0.5) == note)
        #expect(memory.note(of: open.week, opening: 0) == nil)

        // The words say nothing about another week.
        test.finish(.move(-1))
        #expect(memory.note(of: try test.figures().week, opening: 1) == nil)
    }

    @Test
    func `only what stands in their place hides the other calendars`() {
        #expect(Place.Open.hours(.week).hidesOthers && Place.Open.attendance(.year).hidesOthers)
        #expect(Place.Open.settings(nil).hidesOthers)
        #expect(!Place.Open.hours(.year).hidesOthers && !Place.Open.others(.week).hidesOthers)
    }
}
