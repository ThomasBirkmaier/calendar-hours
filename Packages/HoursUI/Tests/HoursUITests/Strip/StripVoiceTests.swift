import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What the strip says to VoiceOver")
struct StripVoiceTests {
    @Test
    func `right after a step the strip names the week that it goes to`() throws {
        let test = try TestSession()
        let strip = test.session.strip
        #expect(strip.name == "Week" && strip.value == "This week, 11 to 17 January")
        test.session.take(strip.next)
        #expect(test.session.isMoving)
        #expect(test.session.strip.value == "Week 3, 18 to 24 January")
        #expect(test.session.figures(at: test.clock.now)?.week.name.dates == "11 – 17 Jan")
    }
}
