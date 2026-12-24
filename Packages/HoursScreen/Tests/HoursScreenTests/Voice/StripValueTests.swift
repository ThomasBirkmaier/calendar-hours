import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct StripValueTests {
    @Test
    func `the strip is named after the periods that it frames`() {
        var screen = Screen.on()
        #expect(StripValue(screen, .british).name == "Week")
        screen.take(.tap(.attendance(.month)), at: start)
        #expect(StripValue(screen, .british).name == "Month")
        screen.take(.tap(.settings(nil)), at: start)
        #expect(StripValue(screen, .british).name == "Year")
    }

    @Test
    func `the value is where the strip goes, not where it is on its way`() {
        var screen = Screen.on()
        screen.take(.move(1), at: start)
        #expect(screen.period(.week, at: start).days.contains(screen.today))
        #expect(StripValue(screen, .british).value == "Week 43, 19 to 25 October")
        screen.take(.move(1), at: start + 0.01)
        #expect(StripValue(screen, .british).value == "Week 44, 26 October to 1 November")
    }

    @Test
    func `the value follows a finger`() {
        var screen = Screen.on()
        let width = screen.scale(at: start).width
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(-2 * width), at: start)
        #expect(StripValue(screen, .british).value == "Week 40, 28 September to 4 October")
    }
}
