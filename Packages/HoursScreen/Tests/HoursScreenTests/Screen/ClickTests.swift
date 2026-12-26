import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// When a click on the strip means a week, whatever has happened before it.
///
/// A mouse reports its touch before each click, as a finger does before it leaves as a tap.
struct ClickTests {
    /// A point in the week under the cursor.
    private static let middle = 220.0

    /// Returns the week that a click means, without a trace in the screen.
    private func click(on screen: Screen, _ moment: Date, at point: Double = middle) -> Int? {
        var screen = screen
        let spot = Spot(left: point, top: 600)
        screen.scroll(.touched(screen.touch?.offset ?? 0, finger: spot), at: moment)
        return screen.tappedWeek(at: point, moment)
    }

    @Test
    func `a click on a strip that a wheel moves only stops it, and the next one is a tap`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(60), at: start)
        #expect(click(on: screen, start) == nil)
        screen.scroll(.rested, at: start)
        #expect(click(on: screen, start + 0.5) == Weeks.number(of: screen.place.day))
    }

    @Test
    func `a click on a strip that a step or a swipe has sent off is no tap until it seems to rest`()
    {
        let screen = Screen.on()
        var (sent, pushed) = (screen, screen)
        sent.take(.visit(week: Weeks.number(of: screen.today) + 3), at: start)
        pushed.drag(along: .across, by: -90, speed: -600)
        for other in [sent, pushed] {
            #expect(click(on: other, start + 0.2) == nil)
            #expect(click(on: other, start + 0.8) == Weeks.number(of: other.place.day))
        }
    }

    /// The scroll view knows nothing of the step, so its momentum runs on unseen for seconds.
    @Test(arguments: [OtherHand.swipe, .key, .today])
    func `a click counts as soon as a step or a swipe during the momentum seems to rest`(
        other: OtherHand
    ) {
        var screen = Screen.on()
        var view = FakeScrollView()
        _ = view.flick(&screen, by: 100, speed: 1_500, until: 0.1)
        other.act(on: &screen, at: view.moment)
        screen.scroll(.moved(view.offset + 90), at: view.moment + 0.1)
        #expect(
            click(on: screen, view.moment + 0.6) == Weeks.number(of: screen.place.day)
        )
    }

    @Test(arguments: OtherHand.allCases)
    func `a click counts at rest whatever has happened before`(other: OtherHand) {
        var screen = Screen.on()
        other.act(on: &screen, at: start)
        #expect(click(on: screen, start + 3, at: 300) != nil)
    }

    /// The finger that has stopped the strip can be reported to leave after the rest, so nothing
    /// but the time tells it from the next one.
    @Test
    func `the finger that has stopped a strip is no tap when it leaves right after the rest`() {
        var screen = Screen.on()
        for offset in [0.0, 60] {
            screen.scroll(.touched(offset), at: start)
            screen.scroll(.moved(offset + 60), at: start)
        }
        #expect(screen.tappedWeek(at: Self.middle, start + 1) == nil)
        screen.scroll(.rested, at: start + 1)
        let week = Weeks.number(of: screen.place.day)
        #expect(screen.tappedWeek(at: Self.middle, start + 1.29) == nil)
        #expect(screen.tappedWeek(at: Self.middle, start + 1.31) == week)
        // A second end of the same movement changes nothing.
        screen.scroll(.rested, at: start + 9)
        #expect(screen.tappedWeek(at: Self.middle, start + 9) == week)
    }

    /// The system may not have reported that the finger has left.
    @Test
    func `a tap counts again when the app comes back`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.comeBack(on: screen.today, at: start + 1)
        #expect(
            screen.tappedWeek(at: Self.middle, start + 2) == Weeks.number(of: screen.place.day)
        )
    }

    @Test
    func `a tap counts at once after a clock that was set back`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(20), at: start)
        screen.scroll(.rested, at: start)
        #expect(screen.tappedWeek(at: Self.middle, start - 0.29) == nil)
        for now in [start - 0.31, start - 3_600] {
            #expect(screen.tappedWeek(at: Self.middle, now) == Weeks.number(of: screen.today))
            #expect(screen.restsFrom(at: now) < now)
        }
    }
}
