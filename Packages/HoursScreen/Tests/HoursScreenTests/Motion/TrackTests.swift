import Foundation
import Testing

@testable import HoursScreen

struct TrackTests {
    private static let spring = Spring(duration: 0.41, bounce: 0.1)

    @Test(arguments: Array(stride(from: 0.0, through: 0.6, by: 0.05)))
    func `a new goal takes over place and speed`(after: Double) {
        var track = Track(at: 0)
        track.go(to: 1, by: Self.spring, at: start, speed: nil)
        let turn = start + after
        let before = track.state(at: turn)
        track.go(to: -4, by: Spring(duration: 0.48, bounce: 0), at: turn, speed: nil)
        #expect(abs(track.state(at: turn).value - before.value) < 1e-6)
        #expect(abs(track.state(at: turn).speed - before.speed) < 1e-6)
        #expect(track.state(at: track.restsFrom(at: turn)) == Moving(value: -4))
    }

    @Test
    func `a finger that lets go gives its own speed`() {
        var track = Track(at: 0)
        track.go(to: 1, by: Self.spring, at: start, speed: -3)
        #expect(track.state(at: start) == Moving(value: 0, speed: -3))
        #expect(track.state(at: start + 0.02).value < 0)
    }

    @Test
    func `a finger holds the number where it is seen`() {
        var track = Track(at: 0)
        track.go(to: 9, by: Self.spring, at: start, speed: nil)
        let seen = track.state(at: start + 0.1).value
        track.hold(at: seen)
        #expect(track.state(at: start + 5) == Moving(value: seen))
        #expect(seen > 0 && seen < 9)
    }

    @Test
    func `a clock that is set back ends the movement`() {
        var track = Track(at: 0)
        track.go(to: 9, by: Self.spring, at: start, speed: nil)
        for now in [start - 0.11, start - 3_600] {
            #expect(track.state(at: now) == Moving(value: 9))
            #expect(track.restsFrom(at: now) < now)
        }
        // A frame may ask a little too early, and the movement still lies before it.
        #expect(track.state(at: start - 0.09) == Moving(value: 0))
        #expect(track.restsFrom(at: start - 0.09) > start)
    }
}
