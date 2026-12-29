import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct PinchTests {
    @Test(arguments: [0.12, 0.3, 0.68, 0.8, 1, 1.2, 2])
    func `a week is as wide as two fingers make it, within bounds`(factor: Double) {
        var screen = Screen.on()
        let width = screen.scale(at: start).width
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(factor), at: start)
        let known = min(max(width * factor, 400.0 / 53), 70)
        #expect(abs(screen.scale(at: start).width - known) < 1e-6)
        #expect(screen.pose(at: start).week == Pose(at: screen.place).week)
    }

    @Test(arguments: [(1.4, Period.Unit.week), (1.0, .week), (0.7, .month), (0.2, .year)])
    func `two fingers that leave frame the nearest period`(factor: Double, unit: Period.Unit) {
        var screen = Screen.on()
        screen.take(.tap(.attendance(.week)), at: start - 9)
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(factor), at: start)
        screen.pinch(.ends, at: start)
        #expect(screen.place.open == .attendance(unit))
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `a step takes the zoom out of the fingers until they come down again`() {
        var screen = Screen.on()
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.6), at: start)
        #expect(screen.pose(at: start).zoom > 1)
        screen.take(.today, at: start)
        screen.pinch(.moves(0.5), at: start)
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `two fingers take the zoom where it is seen, even when an end was lost`() {
        var screen = Screen.on()
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.68), at: start)
        let zoom = screen.pose(at: start).zoom
        screen.pinch(.begins, at: start + 5)
        #expect(screen.pose(at: start + 9).zoom == zoom && zoom > 0.9)
        screen.pinch(.moves(1), at: start + 9)
        #expect(abs(screen.pose(at: start + 9).zoom - zoom) < 1e-9)
    }

    @Test
    func `two fingers that the system takes away leave everything as it was`() {
        var screen = Screen.on()
        let place = screen.place
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.2), at: start)
        screen.pinch(.lost, at: start)
        #expect(screen.place == place && screen.rests(soonAfter: start))
    }

    @Test(arguments: [0, -1, Double.nan])
    func `a factor that two fingers cannot have changes nothing`(factor: Double) {
        var screen = Screen.on()
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.8), at: start)
        let before = screen
        screen.pinch(.moves(factor), at: start)
        #expect(screen == before)
    }

    @Test
    func `a trackpad goes on scrolling after a pinch`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(20), at: start)
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.7), at: start)
        let seen = screen.pose(at: start).week
        screen.pinch(.ends, at: start)
        #expect(screen.pose(at: start).week == seen)
        screen.scroll(.moved(30), at: start)
        #expect(screen.pose(at: start).week > seen)
    }

    @Test
    func `a strip that two fingers stop goes to a whole week before they zoom`() {
        var screen = Screen.on()
        screen.take(.visit(week: Weeks.number(of: screen.today) + 9), at: start)
        screen.pinch(.begins, at: start + 0.2)
        let seen = screen.pose(at: start + 0.2).week
        #expect(seen != seen.rounded())
        #expect(screen.pose(at: start + 2).week == seen.rounded())
    }

    @Test
    func `the end of the momentum leaves the zoom in the fingers`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.8), at: start)
        let zoom = screen.pose(at: start).zoom
        screen.scroll(.rested, at: start)
        #expect(screen.pose(at: start + 1).zoom == zoom)
    }

    @Test
    func `two fingers that stop the strip frame the year that is seen`() {
        var screen = Screen.on()
        screen.take(.visit(week: Weeks.number(of: screen.today) + 40), at: start)
        let touch = start + 0.1
        let seen = screen.day(at: touch)
        screen.pinch(.begins, at: touch)
        screen.pinch(.moves(0.1), at: touch + 0.5)
        #expect(screen.day(at: touch + 0.5) == seen)
        screen.pinch(.ends, at: touch + 0.5)
        #expect(screen.place.period(.year) == Period(.year, containing: seen))
    }

    // The middle between two fingers moves as soon as one of them does less than the other.
    @Test(arguments: [0.3, 0.68, 1.3], [-9.0, 9])
    func `the week under the cursor stays however unevenly two fingers move`(
        factor: Double,
        drift: Double,
    ) {
        var screen = Screen.on()
        let place = screen.place
        screen.scroll(.touched(0, finger: Spot(left: 100, top: 700)), at: start)
        screen.pinch(.begins, at: start)
        let week = screen.pose(at: start).week
        for step in 1...20 {
            screen.scroll(.moved(drift * Double(step)), at: start)
            screen.pinch(.moves(pow(factor, Double(step) / 20)), at: start)
            #expect(screen.pose(at: start).week == week)
        }
        screen.pinch(.ends, at: start)
        screen.scroll(.lifted, at: start)
        // What the system would let run on comes to rest where it is.
        let offset = drift * 20
        #expect(screen.landing(near: offset + drift * 40, at: start) == offset)
        screen.scroll(.moved(offset + drift), at: start)
        screen.scroll(.rested, at: start)
        #expect(screen.place.period(.week) == place.period(.week))
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `a trackpad moves the strip as soon as weeks are seen again after a pinch`() {
        var screen = Screen.on(Day(1, 7, 2_026))
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.scroll(.touched(0), at: start)
        let first = screen.pose(at: start)
        screen.scroll(.moved(10), at: start)
        let second = screen.pose(at: start)
        #expect(second.week == first.week && second.firstWeek > first.firstWeek)
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(8), at: start)
        screen.pinch(.ends, at: start)
        let third = screen.pose(at: start).week
        screen.scroll(.moved(20), at: start)
        #expect(screen.pose(at: start).week > third)
    }

    @Test
    func `the finger that stays moves nothing until it leaves too`() {
        var screen = Screen.on()
        screen.scroll(.touched(0, finger: Spot(left: 100, top: 700)), at: start)
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.9), at: start)
        let week = screen.pose(at: start).week
        // The system tells the end of the pinch only now, after the last finger has left.
        screen.scroll(.moved(-300), at: start + 1)
        #expect(screen.pose(at: start + 1).week == week)
        screen.pinch(.ends, at: start + 1)
        screen.scroll(.lifted, at: start + 1)
        #expect(screen.landing(near: -900, at: start + 1) == -300)
        #expect(screen.rests(soonAfter: start + 1))
    }

    @Test
    func `a finger that comes down on the strip while two zoom does not let it run on`() {
        var screen = Screen.on()
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.9), at: start)
        let week = screen.pose(at: start).week
        screen.scroll(.touched(0, finger: Spot(left: 100, top: 700)), at: start + 1)
        screen.scroll(.moved(-40), at: start + 1)
        screen.pinch(.ends, at: start + 1)
        screen.scroll(.lifted, at: start + 1)
        #expect(screen.landing(near: -900, at: start + 1) == -40)
        screen.scroll(.moved(-300), at: start + 1)
        screen.scroll(.rested, at: start + 1)
        #expect(screen.pose(at: start + 9).week == week)
    }

    @Test
    func `two fingers take over from one that holds the strip above it`() {
        var screen = Screen.on()
        screen.drag(.begins(.across), at: start)
        screen.drag(.moves(-40), at: start)
        screen.pinch(.begins, at: start)
        screen.drag(.moves(-80), at: start)
        screen.drag(.ends(speed: -900), at: start)
        screen.pinch(.ends, at: start)
        // The swipe has come more than half a week far, and it does not count twice.
        let next = Period(.week, containing: screen.today).advanced(by: 1)
        #expect(screen.place.period(.week) == next)
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `the end of a pinch that a step has ended changes nothing`() {
        var screen = Screen.on()
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(0.2), at: start)
        screen.take(.today, at: start)
        screen.pinch(.ends, at: start)
        #expect(screen.place == Place(today: screen.today))
    }
}
