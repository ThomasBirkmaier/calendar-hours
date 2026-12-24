import Foundation
import Testing

@testable import HoursScreen

/// How each week holds the cursor for a short moment.
struct HoldTests {
    /// Returns a screen on which a finger has moved the strip evenly, and when it has done so.
    private func scrolled(weeks: Double, in seconds: Double) -> (screen: Screen, moment: Date) {
        var screen = Screen.on()
        let (steps, width) = (Int(seconds / frame), screen.scale(at: start).width)
        screen.scroll(.touched(0), at: start)
        for step in 1...steps {
            let part = Double(step) / Double(steps)
            screen.scroll(.moved(part * weeks * width), at: start + part * seconds)
        }
        return (screen, start + seconds)
    }

    @Test
    func `the strip lags behind a slow finger that has just left a week`() {
        let first = Screen.on().pose(at: start).week
        for (weeks, seen) in [(0.25, 0.17), (0.5, 0.5), (0.75, 0.83), (1.0, 1.0)] {
            let (screen, moment) = scrolled(weeks: weeks, in: 3)
            #expect(abs(screen.pose(at: moment).week - first - seen) < 0.005)
        }
    }

    @Test
    func `the hand gives the strip its speed, which fades while the finger rests`() {
        let (screen, moment) = scrolled(weeks: 14, in: 1)
        #expect(abs(screen.pose(at: moment).pace - 14) < 1)
        #expect(abs(screen.dial(at: moment, speed: 0).depth - 0.25) < 0.01)
        #expect(screen.pose(at: moment + 0.1).pace < 6)
        #expect(screen.restsFrom(at: moment) > moment + 0.3)
        #expect(screen.dial(at: screen.restsFrom(at: moment), speed: 0).depth == 0.5)
    }

    @Test(arguments: Array(stride(from: 0.02, through: 0.6, by: 0.02)))
    func `a finger that stops a running strip or lets it go does not move it`(after: Double) {
        var screen = Screen.on()
        screen.take(.visit(week: Weeks.number(of: screen.today) + 5), at: start)
        let touch = start + after
        var seen = screen.pose(at: touch).week
        screen.scroll(.touched(0), at: touch)
        #expect(abs(screen.pose(at: touch).week - seen) < 1e-9)
        screen.drag(.begins(.across), at: touch)
        #expect(abs(screen.pose(at: touch).week - seen) < 1e-9)
        screen.drag(.moves(-14), at: touch)
        seen = screen.pose(at: touch).week
        screen.drag(.ends(speed: -900), at: touch)
        #expect(abs(screen.pose(at: touch).week - seen) < 1e-9)
    }
}
