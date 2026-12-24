import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What a click on the strip means, which a mouse reports without a touch before it.
struct ClickTests {
    /// A wheel or a trackpad takes hold of the strip while it rests, so this touch could be a tap.
    @Test
    func `a click on a strip that a wheel moves is no tap, nor is one right after it`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(60), at: start)
        #expect(screen.tappedWeek(at: 220, start) == nil)
        screen.scroll(.rested, at: start)
        #expect(screen.tappedWeek(at: 220, start + 0.1) == nil)
        #expect(screen.tappedWeek(at: 220, start + 0.5) == Weeks.number(of: screen.place.day))
    }

    @Test
    func `a click on a strip that a step or a swipe has sent off is no tap until it seems to rest`()
    {
        let screen = Screen.on()
        var (sent, pushed) = (screen, screen)
        sent.take(.visit(week: Weeks.number(of: screen.today) + 3), at: start)
        pushed.drag(along: .across, by: -90, speed: -600)
        for other in [sent, pushed] {
            #expect(other.tappedWeek(at: 220, start + 0.2) == nil)
            #expect(other.tappedWeek(at: 220, start + 0.8) == Weeks.number(of: other.place.day))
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
            screen.tappedWeek(at: 220, view.moment + 0.6) == Weeks.number(of: screen.place.day)
        )
    }

    /// A mouse sends no touch before its click, so nothing but the time tells the two apart.
    @Test
    func `a click counts again soon after a strip that was stopped has come to rest`() {
        var screen = Screen.on()
        for offset in [0.0, 60] {
            screen.scroll(.touched(offset), at: start)
            screen.scroll(.moved(offset + 60), at: start)
        }
        #expect(screen.tappedWeek(at: 220, start + 1) == nil)
        screen.scroll(.rested, at: start + 1)
        let week = Weeks.number(of: screen.place.day)
        #expect(screen.tappedWeek(at: 220, start + 1.29) == nil)
        #expect(screen.tappedWeek(at: 220, start + 1.31) == week)
        // A second end of the same movement changes nothing.
        screen.scroll(.rested, at: start + 9)
        #expect(screen.tappedWeek(at: 220, start + 9) == week)
    }

    @Test(arguments: OtherHand.allCases)
    func `without a finger on the strip a click counts whatever has happened before`(
        other: OtherHand
    ) {
        var screen = Screen.on()
        other.act(on: &screen, at: start)
        #expect(screen.tappedWeek(at: 300, start + 3) != nil)
    }

    /// The system may not have reported that the finger has left, and a mouse sends no touch.
    @Test
    func `a click counts again when the app comes back`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(20), at: start)
        screen.comeBack(on: screen.today, at: start + 1)
        #expect(screen.tappedWeek(at: 220, start + 2) == Weeks.number(of: screen.place.day))
    }

    @Test
    func `a click counts at once after a clock that was set back`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(20), at: start)
        screen.scroll(.rested, at: start)
        #expect(screen.tappedWeek(at: 220, start - 0.29) == nil)
        for now in [start - 0.31, start - 3_600] {
            #expect(screen.tappedWeek(at: 220, now) == Weeks.number(of: screen.today))
            #expect(screen.restsFrom(at: now) < now)
        }
    }
}
