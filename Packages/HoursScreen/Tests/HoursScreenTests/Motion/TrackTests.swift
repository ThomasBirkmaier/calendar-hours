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

    @Test
    func `a clock that is set back shows no way that ended before a plan was made`() {
        var track = Track(at: 0)
        track.go(to: 9, by: Self.spring, at: start, speed: nil)
        let later = start + 7_200
        track.plan(4, by: Self.spring, at: later + 1, after: later)
        #expect(track.state(at: later) == Moving(value: 9))
        for now in [start, start + 0.1, later - 3_600] {
            #expect(track.state(at: now) == Moving(value: 4))
            #expect(track.restsFrom(at: now) < now)
        }
    }

    @Test
    func `a planned way takes over place and speed when its time has come`() {
        var track = Track(at: 0)
        track.go(to: 1, by: Self.spring, at: start, speed: nil)
        let alone = track
        let turn = start + 0.2
        track.plan(-4, by: Spring(duration: 0.7, bounce: 0), at: turn, after: start)
        #expect(track.goal == -4 && track.state(at: start + 0.19) == alone.state(at: start + 0.19))
        #expect(abs(track.state(at: turn).value - alone.state(at: turn).value) < 1e-9)
        #expect(abs(track.state(at: turn).speed - alone.state(at: turn).speed) < 1e-9)
        let rest = track.restsFrom(at: start)
        #expect(rest > turn + 0.7 && track.restsFrom(at: turn + 0.1) == rest)
        #expect(track.state(at: rest) == Moving(value: -4) && track.restsFrom(at: rest) < rest)
    }

    @Test
    func `a number at rest waits for its planned way`() {
        var track = Track(at: 3)
        track.plan(4, by: Self.spring, at: start + 1, after: start)
        #expect(track.state(at: start + 0.99) == Moving(value: 3))
        #expect(track.restsFrom(at: start + 0.5) > start + 1)
        #expect(track.state(at: start + 1.1).value > 3)
        // A new plan takes the place of the last one.
        track.plan(5, by: Self.spring, at: start + 2, after: start + 0.5)
        #expect(track.state(at: start + 1.9) == Moving(value: 3))
        #expect(track.state(at: start + 9) == Moving(value: 5))
        track.forgetPlan(at: start + 1)
        #expect(track.goal == 3 && track.restsFrom(at: start + 1) == .distantPast)
    }

    @Test
    func `a way that has begun is no plan any more`() {
        var track = Track(at: 0)
        track.go(to: 1, by: Self.spring, at: start, speed: nil)
        track.plan(7, by: Self.spring, at: start + 1, after: start)
        track.forgetPlan(at: start + 1.1)
        #expect(track.goal == 7 && track.state(at: start + 9) == Moving(value: 7))
        // A clock that is set back ends all of it.
        #expect(track.state(at: start - 3_600) == Moving(value: 7))
        track.forgetPlan(at: start - 3_600)
        #expect(track == Track(at: 7))
    }

    @Test(arguments: [0.0, 0.05], [0.12, 1.5])
    func `a number tells when it comes near its goal`(bounce: Double, distance: Double) {
        var track = Track(at: 0)
        #expect(track.arrival(within: distance, at: start) == start)
        track.go(to: 30, by: Spring(duration: 0.48, bounce: bounce), at: start, speed: nil)
        let arrival = track.arrival(within: distance, at: start)
        let left = stride(from: 0, through: 2, by: 0.005)
            .map { abs(track.state(at: arrival + $0).value - 30) }
        #expect(left.allSatisfy { $0 < distance + 0.001 })
        #expect(abs(track.state(at: arrival - 0.1).value - 30) > distance)
        #expect(track.arrival(within: distance, at: start + 5) == start + 5)
    }
}
