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
    private func open(_ taps: Place.Open...) -> Place.Open? {
        while test.session.screen.place.open != nil { test.finish(.back) }
        for tap in taps { test.finish(.tap(tap)) }
        return test.session.screen.open
    }

    @Test
    func `the list keeps its length of time until everything rests without it`() {
        var memory = HomeMemory()
        let (list, hours) = (open(.others(.month)), open(.hours(.month)))
        #expect(memory.list(with: list) == .month)
        memory.keep(list)
        memory.rest(with: list)
        #expect(memory.list(with: hours) == .month)
        memory.keep(hours)
        #expect(memory.list(with: hours) == .month)
        memory.rest(with: hours)
        #expect(memory.list(with: hours) == nil)
    }

    @Test
    func `the last days on site keep their sign until others open`() {
        var memory = HomeMemory()
        #expect(memory.daysOnSite(with: open()) == nil)
        memory.keep(open(.attendance(.week)))
        #expect(memory.daysOnSite(with: open()) == .week)
        memory.keep(open())
        memory.keep(open(.hours(.year)))
        #expect(memory.daysOnSite(with: open(.hours(.year))) == .week)
        // It counts in the same frame, before the view has noted it.
        #expect(memory.daysOnSite(with: open(.attendance(.year))) == .year)
        #expect(memory.daysOnSite(with: open(.remaining)) == .month)
    }

    @Test(arguments: [false, true])
    func `titles take the place of the list only when it was open before`(isWork: Bool) throws {
        let calendar = try #require(try test.figures().others?.all.first?.id.calendar)
        let titles = isWork ? Place.Open.work(.week) : .other(calendar, .week)
        var memory = HomeMemory()
        #expect(memory.stage(with: open()) == .line && memory.stage(with: open(titles)) == .line)
        let list = open(.others(.week))
        #expect(memory.stage(with: list) == .list)
        memory.keep(list)
        // It counts in the same frame, before the view has noted it, and as long as they are open.
        #expect(memory.stage(with: open(.others(.week), titles)) == .eventsAfterList)
        memory.keep(open(.others(.week), titles))
        #expect(memory.stage(with: open(.others(.week), titles)) == .eventsAfterList)
        // Back in the list, the line still goes with the events.
        #expect(memory.stage(with: list) == .listAfterEvents)
        memory.keep(list)
        #expect(memory.stage(with: list) == .listAfterEvents)
        memory.keep(open())
        #expect(memory.stage(with: open(titles)) == .line)
    }

    @Test
    func `the list covers its length of time only while it is open itself`() throws {
        let calendar = try #require(try test.figures().others?.all.first?.id.calendar)
        #expect(open(.others(.month))?.unitOfList == .month)
        // The titles of the calendar have the place of the list then.
        #expect(open(.others(.month), .other(calendar, .month))?.unitOfList == nil)
        #expect(open(.other(calendar, .month))?.unitOfList == nil)
        #expect(open(.others(.week), .settings(nil))?.unitOfList == nil)
    }
}
