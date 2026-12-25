import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Days on site in a session", .timeLimit(.minutes(1)))
struct SessionOnSiteTests {
    /// Takes away the only title of the invented calendars that stands for a commute.
    private static func dropCommute(in settings: inout SettingsDocument) {
        let title = EventTitle("Office commute")
        settings.select(title, in: .commute, isSelected: false, at: .now)
    }

    @Test
    func `without a commute title there are no days on site from the start on`() async throws {
        let test = try TestSession(Self.dropCommute)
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
        try test.session.desk.store.change(Self.dropCommute)
        // The settings are there, but nothing on the screen has followed them yet.
        #expect(test.session.screen.place.open == .attendance(.month))
        #expect(test.session.figures(at: test.clock.now)?.month.onSite != nil)
        await test.until { $0.figures(at: test.clock.now)?.month.onSite == nil }
        #expect(!test.session.screen.place.countsDaysOnSite)
        #expect(test.session.screen.place.open == .hours(.month))
    }
}
