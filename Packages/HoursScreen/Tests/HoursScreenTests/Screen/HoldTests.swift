import Foundation
import Testing

@testable import HoursScreen

/// How each week holds the cursor for a short moment.
struct HoldTests {
    private static let finger = Spot(left: 60, top: 600)

    /// Returns a screen on which a finger has moved the strip evenly, and when it has done so.
    ///
    /// A finger may leave the strip before, so that only its momentum moves it.
    private func scrolled(
        weeks: Double,
        in seconds: Double,
        after touch: [Scroll] = [.touched(0, finger: finger)],
    ) -> (screen: Screen, moment: Date) {
        var screen = Screen.on()
        let (steps, width) = (Int(seconds / frame), screen.scale(at: start).width)
        for scroll in touch { screen.scroll(scroll, at: start) }
        for step in 1...steps {
            let part = Double(step) / Double(steps)
            screen.scroll(.moved(part * weeks * width), at: start + part * seconds)
        }
        return (screen, start + seconds)
    }

    @Test(arguments: [0.5, 3])
    func `the strip lags behind a finger that has just left a week, however fast it is`(
        seconds: Double
    ) {
        let first = Screen.on().pose(at: start).week
        for (weeks, seen) in [(0.25, 0.17), (0.5, 0.5), (0.75, 0.83), (1.0, 1.0)] {
            let (screen, moment) = scrolled(weeks: weeks, in: seconds)
            #expect(abs(screen.pose(at: moment).week - first - seen) < 0.005)
        }
    }

    @Test
    func `the momentum gives the strip its speed, which fades when it ends`() {
        let flick = [Scroll.touched(0, finger: Self.finger), .lifted]
        let (screen, moment) = scrolled(weeks: 14, in: 1, after: flick)
        let speed = screen.pose(at: moment).pace
        #expect(abs(speed - 14) < 1)
        #expect(abs(screen.dial(in: screen.pose(at: moment), speed: speed).depth - 0.25) < 0.01)
        #expect(screen.pose(at: moment + 0.1).pace < 6)
        #expect(screen.restsFrom(at: moment) > moment + 0.3)
        #expect(screen.pose(at: screen.restsFrom(at: moment)).pace == 0)
    }

    /// A trackpad says at once that no finger lies on the strip.
    @Test(arguments: [[Scroll.touched(0, finger: Self.finger)], [.touched(0), .lifted]])
    func `the strip rests as soon as the hand does`(touch: [Scroll]) {
        var (screen, moment) = scrolled(weeks: 5.3, in: 0.5, after: touch)
        let seen = screen.pose(at: moment).week
        #expect(screen.pose(at: moment + 0.05).week == seen)
        screen.scroll(.lifted, at: moment + 1)
        #expect(screen.pose(at: moment + 1.5).week == seen)
    }

    @Test
    func `a finger that slows down is followed to the end`() {
        var screen = Screen.on()
        let width = screen.scale(at: start).width
        screen.scroll(.touched(0, finger: Self.finger), at: start)
        let weeks = (0..<120)
            .map { step in
                let moment = start + Double(step) * frame
                screen.scroll(.moved(width * 6 * (1 - exp(-Double(step) / 6))), at: moment)
                return screen.pose(at: moment).week
            }
        #expect(zip(weeks, weeks.dropFirst()).allSatisfy { $0 < $1 })
    }

    @Test
    func `a strip that is caught as it runs stands still under the finger`() {
        let flick = [Scroll.touched(0, finger: Self.finger), .lifted]
        let (running, moment) = scrolled(weeks: 9.3, in: 0.5, after: flick)
        let seen = running.pose(at: moment).week
        for hand in [Self.finger, nil] {
            var screen = running
            screen.scroll(.touched(400, finger: hand), at: moment)
            #expect(abs(screen.pose(at: moment).week - seen) < 1e-9)
            #expect(abs(screen.pose(at: moment + 0.5).week - seen) < 1e-9)
        }
        var screen = running
        screen.drag(.begins(.across), at: moment)
        #expect(abs(screen.pose(at: moment).week - seen) < 1e-9)
        #expect(abs(screen.pose(at: moment + 0.5).week - seen) < 1e-9)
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
