import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Days on site in a session", .timeLimit(.minutes(1)))
struct SessionOnSiteTests {
    @Test
    func `without a commute calendar there are no days on site from the start on`() async throws {
        let test = try TestSession { $0.countDaysOnSite(false) }
        #expect(!test.session.screen.place.countsDaysOnSite)
        await test.follow()
        #expect(!test.session.screen.place.countsDaysOnSite)
        let counting = try TestSession()
        #expect(counting.session.screen.place.countsDaysOnSite)
    }

    @Test
    func `an open rate turns into hours together with the figures`() async throws {
        let test = try TestSession()
        await test.follow()
        test.session.take(.tap(.attendance(.month)))
        test.rest()
        #expect(test.session.figures(at: test.clock.now)?.month.onSite != nil)
        try test.session.desk.store.change { $0.countDaysOnSite(false) }
        // The settings are there, but nothing on the screen has followed them yet.
        #expect(test.session.screen.place.open == .attendance(.month))
        #expect(test.session.figures(at: test.clock.now)?.month.onSite != nil)
        await test.until { $0.figures(at: test.clock.now)?.month.onSite == nil }
        #expect(!test.session.screen.place.countsDaysOnSite)
        #expect(test.session.screen.place.open == .hours(.month))
    }
}
