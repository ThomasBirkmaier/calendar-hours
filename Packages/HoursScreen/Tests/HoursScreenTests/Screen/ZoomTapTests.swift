import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What a touch and a click mean while the strip zooms.
struct ZoomTapTests {
    private static let units: [Place.Open] = [.hours(.week), .hours(.month), .hours(.year)]

    /// The week under the cursor stands still, but the others run, those at the edges the fastest.
    @Test(arguments: units, units)
    func `a click on a strip that zooms goes to no week that is not almost at its place`(
        first: Place.Open,
        second: Place.Open,
    ) {
        var screen = Screen.on()
        screen.take(.tap(first), at: start - 9)
        screen.take(.tap(second), at: start)
        let rest = screen.scale(at: start + 9)
        for moment in stride(from: start + frame, to: start + 0.55, by: frame) {
            for point in stride(from: 20.0, through: 420, by: 40) {
                guard let week = screen.tappedWeek(at: point, moment) else { continue }
                #expect(abs(rest.middle(of: week) - point) <= rest.width)
            }
        }
        #expect(screen.tappedWeek(at: 220, start + 0.55) != nil)
    }

    @Test
    func `a touch on a strip that still zooms is no tap, however late the finger leaves`() {
        var screen = Screen.on()
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.4), at: start)
        screen.pinch(.ends, at: start)
        screen.scroll(.touched(0), at: start + 0.1)
        #expect(screen.tappedWeek(at: 300, start + 2) == nil)
        screen.scroll(.rested, at: start + 2)
        screen.scroll(.touched(0), at: start + 3)
        #expect(screen.tappedWeek(at: 300, start + 3) != nil)
    }
}
