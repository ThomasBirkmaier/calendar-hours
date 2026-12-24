import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct PinchTests {
    @Test(arguments: [0.12, 0.3, 0.68, 0.8, 1, 1.2, 2])
    func `a week is as wide as two fingers make it, within bounds`(factor: Double) {
        var screen = Screen.on()
        let width = screen.scale(at: start).width
        screen.pinch(by: 1, at: start)
        screen.pinch(by: factor, at: start)
        let known = min(max(width * factor, 400.0 / 53), 70)
        #expect(abs(screen.scale(at: start).width - known) < 1e-6)
        #expect(screen.pose(at: start).week == Pose(at: screen.place).week)
    }

    @Test(arguments: [(1.4, Period.Unit.week), (1.0, .week), (0.7, .month), (0.2, .year)])
    func `two fingers that leave frame the nearest period`(factor: Double, unit: Period.Unit) {
        var screen = Screen.on()
        screen.take(.tap(.attendance(.week)), at: start - 9)
        screen.pinch(by: 1, at: start)
        screen.pinch(by: factor, at: start)
        screen.endPinch(at: start)
        #expect(screen.place.open == .attendance(unit))
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `only the change since the first report counts, even after a step in between`() {
        var screen = Screen.on()
        screen.pinch(by: 0.9, at: start)
        #expect(screen.pose(at: start).zoom == 0)
        screen.pinch(by: 0.6, at: start)
        let zoom = screen.pose(at: start).zoom
        #expect(zoom > 0.9)
        screen.take(.today, at: start)
        screen.pinch(by: 0.6, at: start)
        #expect(abs(screen.pose(at: start).zoom - zoom) < 1e-6)
    }

    @Test
    func `the first finger goes on scrolling after a pinch`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(20), at: start)
        screen.pinch(by: 1, at: start)
        screen.pinch(by: 0.7, at: start)
        let seen = screen.pose(at: start).week
        screen.endPinch(at: start)
        #expect(screen.pose(at: start).week == seen)
        screen.scroll(.moved(30), at: start)
        #expect(screen.pose(at: start).week > seen)
    }

    @Test
    func `the end of the momentum leaves the zoom in the fingers`() {
        var screen = Screen.on()
        screen.scroll(.touched(0), at: start)
        screen.pinch(by: 1, at: start)
        screen.pinch(by: 0.8, at: start)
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
        screen.pinch(by: 1, at: touch)
        screen.pinch(by: 0.1, at: touch + 0.5)
        #expect(screen.day(at: touch + 0.5) == seen)
        screen.endPinch(at: touch + 0.5)
        #expect(screen.place.period(.year) == Period(.year, containing: seen))
    }

    @Test
    func `the strip follows the fingers in the same direction as soon as weeks are seen again`() {
        var screen = Screen.on(Day(1, 7, 2_026))
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.scroll(.touched(0), at: start)
        screen.pinch(by: 1, at: start)
        let first = screen.pose(at: start).week
        screen.scroll(.moved(10), at: start)
        let second = screen.pose(at: start).week
        #expect(second < first)
        screen.pinch(by: 8, at: start)
        screen.scroll(.moved(20), at: start)
        #expect(screen.pose(at: start).week > second)
    }

    @Test
    func `two fingers take over from one that holds the strip above it`() {
        var screen = Screen.on()
        screen.drag(.begins(.across), at: start)
        screen.drag(.moves(-40), at: start)
        screen.pinch(by: 1, at: start)
        screen.drag(.moves(-80), at: start)
        screen.drag(.ends(speed: -900), at: start)
        screen.endPinch(at: start)
        // The swipe has come more than half a week far, and it does not count twice.
        let next = Period(.week, containing: screen.today).advanced(by: 1)
        #expect(screen.place.period(.week) == next)
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `the end of a pinch that a step has ended changes nothing`() {
        var screen = Screen.on()
        screen.pinch(by: 1, at: start)
        screen.pinch(by: 0.2, at: start)
        screen.take(.today, at: start)
        screen.endPinch(at: start)
        #expect(screen.place == Place(today: screen.today))
    }
}
