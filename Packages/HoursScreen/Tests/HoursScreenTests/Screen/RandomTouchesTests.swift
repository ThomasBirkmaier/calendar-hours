import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Touches, steps and pinches in any order, as a restless hand and the system send them.
struct RandomTouchesTests {
    /// The most that a touch may move the picture at once.
    ///
    /// Nobody sees the last trace of a movement, which is left out.
    private struct Leap {
        static let trace = 6e-4
        var week = Self.trace
        var zoom = Self.trace
        var opening = Self.trace
    }

    /// What the fingers have reported last.
    private struct Hand {
        var offset = 0.0
        var way = 0.0
        var spread = 1.0
    }

    private static let opens: [Place.Open] = [
        .hours(.week), .hours(.month), .hours(.year), .attendance(.week), .attendance(.month),
        .attendance(.year), .settings(nil), .others(.week), .remaining,
    ]

    @Test(arguments: 0..<100)
    func `nothing jumps, and in the end everything rests where the place wants it`(seed: Int) {
        var dice = Dice(seed + 1)
        var screen = Screen.on()
        var moment = start
        var hand = Hand()
        for _ in 0..<80 {
            moment += Double.random(in: 0...0.25, using: &dice)
            let before = screen.pose(at: moment)
            let leap = act(&screen, &hand, at: moment, &dice)
            let after = screen.pose(at: moment)
            #expect(abs(after.week - before.week) <= leap.week)
            #expect(abs(after.zoom - before.zoom) <= leap.zoom)
            // A push can lead a little beyond the ends of the opening, which nobody sees.
            let openings = [before, after].map { $0.opening.part(of: 0...1) }
            #expect(abs(openings[1] - openings[0]) <= leap.opening)
            #expect(abs(after.share - before.share) <= Leap.trace)
            #expect(abs(after.settings - before.settings) <= Leap.trace)
            #expect(screen.tellsOfWeekUnderCursor(at: moment))
        }
        screen.drag(.lost, at: moment)
        screen.endPinch(at: moment)
        screen.scroll(.rested, at: moment)
        #expect(screen.rests(soonAfter: moment))
    }

    private func act(
        _ screen: inout Screen,
        _ hand: inout Hand,
        at moment: Date,
        _ dice: inout Dice,
    ) -> Leap {
        switch Int.random(in: 0..<16, using: &dice) {
        case 0: screen.scroll(.touched(hand.offset), at: moment)
        case 1...4:
            let way = Double.random(in: -120...120, using: &dice)
            let width = screen.scale(at: moment).width
            hand.offset += way
            screen.scroll(.moved(hand.offset), at: moment)
            return Leap(week: abs(way) / width + Leap.trace)
        case 5: screen.scroll(.rested, at: moment)
        case 6 where screen.offset == nil:
            hand.offset = 0
            screen.scroll(.moved(0), at: moment)
        case 7...10: return drag(&screen, &hand, at: moment, &dice)
        case 11...13: return pinch(&screen, &hand, at: moment, &dice)
        default: return step(&screen, at: moment, &dice)
        }
        return Leap()
    }

    private func drag(
        _ screen: inout Screen,
        _ hand: inout Hand,
        at moment: Date,
        _ dice: inout Dice,
    ) -> Leap {
        switch Int.random(in: 0..<4, using: &dice) {
        case 0:
            hand.way = 0
            screen.drag(.begins(Bool.random(using: &dice) ? .down : .across), at: moment)
        case 1:
            let seen = screen.pose(at: moment).unit
            screen.drag(.ends(speed: .random(in: -2_000...2_000, using: &dice)), at: moment)
            return seen == .year ? Leap(week: .infinity) : Leap()
        default:
            let step = Double.random(in: -60...60, using: &dice)
            hand.way += step
            screen.drag(.moves(hand.way), at: moment)
            return Leap(
                week: 2 * abs(step) / 56 + Leap.trace,
                opening: abs(step) / screen.room.way(days: 5) + Leap.trace,
            )
        }
        return Leap()
    }

    private func pinch(
        _ screen: inout Screen,
        _ hand: inout Hand,
        at moment: Date,
        _ dice: inout Dice,
    ) -> Leap {
        guard Int.random(in: 0..<4, using: &dice) > 0 else {
            hand.spread = 1
            screen.endPinch(at: moment)
            return Leap()
        }
        let factor = Double.random(in: 0.7...1.4, using: &dice)
        hand.spread *= factor
        screen.pinch(by: hand.spread, at: moment)
        // The steps from zoom to zoom are at least as long as that from a week to a quarter.
        return Leap(zoom: abs(log(factor)) / log(56.0 / 38) + Leap.trace)
    }

    private func step(_ screen: inout Screen, at moment: Date, _ dice: inout Dice) -> Leap {
        let open = Self.opens.randomElement(using: &dice) ?? .rules
        let day = screen.today.advanced(by: Int.random(in: -900...900, using: &dice))
        let steps: [Step] = [
            .tap(open), .day(day), .move(Int.random(in: -3...3, using: &dice)), .today, .back,
            .visit(week: Weeks.number(of: day)),
        ]
        let seen = screen.pose(at: moment).unit
        screen.take(steps.randomElement(using: &dice) ?? .back, at: moment)
        // Another year replaces the one that is seen and does not run past.
        return seen == .year ? Leap(week: .infinity) : Leap()
    }
}
