import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct DragTests {
    @Test
    func `however fast a finger is, nothing runs far beyond its goal`() {
        var screen = Screen.on()
        screen.drag(along: .across, by: -60, speed: -9_000)
        screen.drag(along: .down, by: 90, speed: 9_000)
        let goal = Pose(at: screen.place)
        for moment in stride(from: start + 0.1, to: screen.restsFrom(at: start + 0.1), by: frame) {
            let seen = screen.pose(at: moment)
            #expect(seen.week < goal.week + 0.25 && seen.opening < goal.opening + 0.25)
        }
    }

    @Test
    func `a finger that the system takes away leaves everything as it was`() {
        var screen = Screen.on()
        let place = screen.place
        for axis in [Drag.Axis.down, .across] {
            screen.drag(.begins(axis), at: start)
            screen.drag(.moves(130), at: start)
            screen.drag(.lost, at: start)
        }
        #expect(screen.place == place && screen.rests(soonAfter: start))
        screen.drag(.lost, at: start + 9)
        #expect(screen.restsFrom(at: start + 9) < start + 9)
    }

    @Test
    func `a finger that comes before the last one has left takes over from it`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.month)), at: start - 9)
        screen.drag(.begins(.across), at: start)
        screen.drag(.moves(-50), at: start)
        // With a month open nothing can be pulled down, so nothing holds the strip any more.
        screen.drag(.begins(.down), at: start)
        screen.drag(.moves(50), at: start)
        #expect(screen.rests(soonAfter: start))
    }

    @Test
    func `two fingers zoom the strip even when one of them lies above it`() {
        for axis in [Drag.Axis.down, .across] {
            var screen = Screen.on()
            let week = screen.place.period(.week)
            screen.scroll(.touched(0), at: start)
            screen.pinch(.begins, at: start)
            screen.drag(.begins(axis), at: start)
            screen.pinch(.moves(0.1), at: start)
            screen.drag(.moves(120), at: start)
            #expect(screen.pose(at: start).unit == .year && screen.pose(at: start).opening == 0)
            screen.pinch(.ends, at: start)
            // The finger above the strip leaves last, and still it moves nothing.
            screen.drag(.moves(140), at: start)
            screen.drag(.ends(speed: 0), at: start)
            screen.scroll(.rested, at: start)
            #expect(screen.place.open == .hours(.year))
            #expect(screen.place.period(.week) == week && screen.rests(soonAfter: start))
        }
    }

    @Test
    func `a finger above the strip takes it out of the hand that scrolls it, and back`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(-10), at: start)
        let seen = screen.pose(at: start).week
        screen.drag(along: .across, by: 5, speed: 0)
        screen.scroll(.rested, at: start)
        // A swipe that is too short leaves the cursor on a whole week.
        #expect(seen != seen.rounded() && screen.rests(soonAfter: start))
        screen.drag(.begins(.across), at: start + 9)
        screen.scroll(.touched(0), at: start + 9)
        screen.drag(.ends(speed: 900), at: start + 9)
        #expect(screen.place.period(.year) == Period(.year, containing: screen.today))
    }
}
