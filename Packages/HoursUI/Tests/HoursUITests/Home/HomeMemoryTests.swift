import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What fades after something has opened in its place")
struct HomeMemoryTests {
    @Test
    func `the other calendars are kept while something stands in their place`() async throws {
        let test = try TestSession()
        await test.follow()
        var memory = HomeMemory()
        let rest = try test.figures()
        memory.keep(rest)
        test.finish(.tap(.hours(.week)))
        let open = try test.figures()
        #expect(open.others == nil && rest.others != nil)
        memory.keep(open)
        #expect(memory.others == rest.others)
    }

    @Test
    func `only what stands in their place hides the other calendars`() {
        #expect(Place.Open.hours(.week).hidesOthers && Place.Open.attendance(.year).hidesOthers)
        #expect(Place.Open.settings(nil).hidesOthers)
        #expect(!Place.Open.hours(.year).hidesOthers && !Place.Open.others(.week).hidesOthers)
    }
}
