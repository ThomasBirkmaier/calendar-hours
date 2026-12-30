import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What a touch on the strip means when it leaves.
struct TapTests {
    @Test
    func `[SR-6448df5fbd7e/AK-yqtx] a touch that stops the strip is no tap, the next one is`() {
        var screen = Screen.on()
        var view = FakeScrollView()
        _ = view.flick(&screen, by: 100, speed: 4_000, until: 0.3)
        screen.scroll(.touched(view.offset), at: view.moment)
        #expect(screen.tappedWeek(at: 300, view.moment) == nil)
        screen.scroll(.rested, at: view.moment)
        let later = view.moment + 3
        screen.scroll(.touched(0), at: later)
        #expect(screen.tappedWeek(at: 220, later) == Weeks.number(of: screen.place.day))
        #expect(screen.tappedWeek(at: 220 + 56, later) == Weeks.number(of: screen.place.day) + 1)
    }

    @Test
    func `a tap counts right after a finger that has moved the strip`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(56), at: start)
        screen.scroll(.rested, at: start)
        screen.scroll(.touched(0), at: start + 0.1)
        #expect(screen.tappedWeek(at: 220, start + 0.2) == Weeks.number(of: screen.place.day))
    }

    /// The scroll view may report its rest before the finger is known to have left.
    @Test
    func `a rest that is reported first takes no tap away`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.rested, at: start + 0.1)
        #expect(screen.tappedWeek(at: 220, start + 0.1) == Weeks.number(of: screen.today))
    }

    @Test(arguments: [440.0, 1_280, 2_560])
    func `a tap beside a year means no week`(width: Double) {
        var screen = Screen.on()
        screen.adapt(to: Room(size: Size(width: width, height: 860)), at: start)
        let weeks = Weeks.touching(screen.place.period(.year))
        #expect(screen.tappedWeek(at: 4, start) != nil)
        screen.take(.tap(.hours(.year)), at: start - 9)
        #expect(screen.tappedWeek(at: 4, start) == nil)
        #expect(screen.tappedWeek(at: width - 4, start) == nil)
        let ends = [weeks.lowerBound, weeks.upperBound]
        let points = ends.map { screen.scale(at: start).middle(of: $0) }
        #expect(points.map { screen.tappedWeek(at: $0, start) } == ends)
    }

    @Test
    func `an offset that is reported again takes no tap away`() {
        var screen = Screen.on()
        screen.scroll(.touched(60), at: start)
        screen.scroll(.moved(60), at: start)
        #expect(screen.tappedWeek(at: 220, start) == Weeks.number(of: screen.today))
    }

    @Test
    func `in a year every week can be hit while the cursor runs, because the strip stands still`() {
        var screen = Screen.on()
        let first = Weeks.number(of: screen.today)
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.take(.visit(week: first - 30), at: start)
        let point = screen.scale(at: start).middle(of: first - 10)
        #expect(screen.tappedWeek(at: point, start + 0.1) == first - 10)
        screen.scroll(.touched(0), at: start + 0.1)
        #expect(screen.tappedWeek(at: point, start + 0.2) == first - 10)
    }

    @Test
    func `a year that glides in is hit only when it seems to rest`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start)
        screen.take(.move(1), at: start + 0.3)
        #expect(screen.tappedWeek(at: 220, start + 0.5) == nil)
        #expect(screen.tappedWeek(at: 220, start + 2) != nil)
    }

    /// Whatever the other hand does, a tap would undo it and go to a week that nobody aimed at.
    @Test(arguments: OtherHand.allCases)
    func `a finger that rests on the strip while another hand does something leaves as no tap`(
        other: OtherHand
    ) {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        #expect(screen.tappedWeek(at: 300, start) != nil)
        other.act(on: &screen, at: start + 0.1)
        other.act(on: &screen, at: start + 0.2)
        #expect(screen.tappedWeek(at: 300, start + 3) == nil)
        screen.scroll(.rested, at: start + 3)
        #expect(screen.tappedWeek(at: 300, start + 3.1) == nil)
        #expect(screen.tappedWeek(at: 300, start + 4) != nil)
    }

    @Test(arguments: [OtherHand.pinch, .pull, .swipe])
    func `a touch beside a finger that holds something is no tap`(other: OtherHand) {
        var screen = Screen.on()
        other.begin(on: &screen, at: start)
        screen.scroll(.touched(0), at: start)
        #expect(screen.tappedWeek(at: 300, start) == nil)
    }

    @Test
    func `a touch is a tap as soon as the strip seems to rest`() {
        for after in stride(from: 0.02, through: 0.8, by: 0.02) {
            var screen = Screen.on()
            screen.take(.visit(week: Weeks.number(of: screen.today) + 1), at: start)
            let touch = start + after
            let speed = screen.motion.speed(of: .week, at: touch)
            screen.scroll(.touched(0), at: touch)
            #expect((screen.tappedWeek(at: 220, touch) == nil) == (speed > 0.6))
        }
    }
}
