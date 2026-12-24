import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What the strip says to VoiceOver", .timeLimit(.minutes(1)))
struct StripVoiceTests {
    @Test(arguments: [CalendarAccess.undecided, .denied])
    func `without calendar access the strip says nothing`(access: CalendarAccess) throws {
        let test = try TestSession(access: access)
        #expect(test.session.strip == nil)
    }

    @Test
    func `the strip speaks as soon as the person grants the access`() async throws {
        let test = try TestSession(access: .undecided)
        await test.follow { $0.model.reading != nil }
        #expect(test.session.strip == nil)
        try await test.session.model.requestAccess()
        await test.until { $0.strip != nil }
        #expect(test.session.strip?.value == "This week, 11 to 17 January")
    }

    @Test
    func `right after a step the strip names the week that it goes to`() throws {
        let test = try TestSession()
        let strip = try #require(test.session.strip)
        #expect(strip.name == "Week")
        test.session.take(strip.next)
        #expect(test.session.isMoving)
        #expect(test.session.strip?.value == "Week 3, 18 to 24 January")
        #expect(test.session.figures(at: test.clock.now)?.week.name.dates == "11 – 17 Jan")
    }
}
