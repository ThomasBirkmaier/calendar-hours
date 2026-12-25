import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What fades after something has opened or closed")
struct HomeMemoryTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns where the person is after some taps at rest.
    private func place(_ taps: Place.Open...) -> Place {
        while test.session.screen.place.open != nil { test.finish(.back) }
        for tap in taps { test.finish(.tap(tap)) }
        return test.session.screen.place
    }

    @Test
    func `the list keeps its length of time until everything rests without it`() {
        var memory = HomeMemory()
        let (list, hours) = (place(.others(.month)), place(.hours(.month)))
        #expect(memory.list(at: list) == .month)
        memory.keep(list)
        memory.rest(at: list)
        #expect(memory.list(at: hours) == .month)
        memory.keep(hours)
        #expect(memory.list(at: hours) == .month)
        memory.rest(at: hours)
        #expect(memory.list(at: hours) == nil)
    }

    @Test
    func `the last days on site keep their sign until others open`() {
        var memory = HomeMemory()
        #expect(memory.rate(at: place()) == nil)
        memory.keep(place(.attendance(.week)))
        #expect(memory.rate(at: place()) == .tap(.attendance(.week)))
        memory.keep(place())
        memory.keep(place(.hours(.year)))
        #expect(memory.rate(at: place(.hours(.year))) == .tap(.attendance(.week)))
        // It counts in the same frame, before the view has noted it.
        #expect(memory.rate(at: place(.attendance(.year))) == .tap(.attendance(.year)))
        #expect(memory.rate(at: place(.remaining)) == .tap(.attendance(.month)))
    }

    @Test
    func `the events of a calendar take the place of the list only when it was open before`()
        throws
    {
        let calendar = try #require(try test.figures().others?.all.first).id
        let open = Place.Open.other(calendar, .week)
        var memory = HomeMemory()
        #expect(memory.stage(at: place()) == .line && memory.stage(at: place(open)) == .line)
        let list = place(.others(.week))
        #expect(memory.stage(at: list) == .list)
        memory.keep(list)
        // It counts in the same frame, before the view has noted it, and as long as they are open.
        #expect(memory.stage(at: place(.others(.week), open)) == .eventsAfterList)
        memory.keep(place(.others(.week), open))
        #expect(memory.stage(at: place(.others(.week), open)) == .eventsAfterList)
        // Back in the list, the line still goes with the events.
        #expect(memory.stage(at: list) == .listAfterEvents)
        memory.keep(list)
        #expect(memory.stage(at: list) == .listAfterEvents)
        memory.keep(place())
        #expect(memory.stage(at: place(open)) == .line)
    }

    @Test
    func `only what stands in their place hides the other calendars`() {
        #expect(Place.Open.hours(.week).hidesOthers && Place.Open.attendance(.year).hidesOthers)
        #expect(Place.Open.settings(nil).hidesOthers)
        #expect(!Place.Open.hours(.year).hidesOthers && !Place.Open.others(.week).hidesOthers)
    }

    @Test
    func `the list covers its length of time only while it is open itself`() throws {
        let calendar = try #require(try test.figures().others?.all.first).id
        #expect(place(.others(.month)).unitOfList == .month)
        // The events of the calendar have the place of the list then.
        #expect(place(.others(.month), .other(calendar, .month)).unitOfList == nil)
        #expect(place(.other(calendar, .month)).unitOfList == nil)
        #expect(place(.others(.week), .settings(nil)).unitOfList == nil)
    }
}
