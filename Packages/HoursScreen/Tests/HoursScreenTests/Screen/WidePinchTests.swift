import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Two fingers on the strip of a wide window, where a month has weeks as wide as a week alone.
struct WidePinchTests {
    private static let widths = [756.0, 1_120, 2_560]
    private static let opens = [Place.Open.hours(.week), .hours(.month), .hours(.year)]

    /// Returns a screen in a window at rest with something open.
    private func screen(_ width: Double, _ open: Place.Open) -> Screen {
        var screen = Screen(.none(on: Day(14, 10, 2_026)), room: .window(width))
        screen.take(.tap(open), at: start - 9)
        return screen
    }

    @Test(arguments: widths, opens)
    func `fingers that only come down change nothing`(width: Double, open: Place.Open) {
        var screen = screen(width, open)
        let (place, seen) = (screen.place, screen.pose(at: start))
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(1), at: start)
        let held = screen.pose(at: start)
        #expect(held.zoom == seen.zoom && held.framing == seen.framing)
        #expect(held.framesYear == seen.framesYear && held.oneMonth == seen.oneMonth)
        screen.pinch(.ends, at: start)
        #expect(screen.place == place && screen.rests(soonAfter: start))
    }

    @Test(arguments: widths, opens)
    func `a week is as wide as the fingers make it, from the first move on`(
        width: Double,
        open: Place.Open,
    ) {
        var screen = screen(width, open)
        let first = screen.scale(at: start).width
        let ends = [Pose.zooms.upperBound, 0].map(screen.scale(at: start).width)
        let most = 0.031 * Pose.zooms.upperBound / log(ends[1] / ends[0])
        screen.pinch(.begins, at: start)
        var zoom = screen.pose(at: start).zoom
        for step in 1...40 {
            let factor = exp((open == .hours(.year) ? 0.03 : -0.03) * Double(step))
            screen.pinch(.moves(factor), at: start + Double(step) / 40)
            let known = (first * factor).clamped(to: ends[0]...ends[1])
            #expect(abs(screen.scale(at: start + 1).width - known) < 1e-9)
            // The picture goes with them, without a leap over what it does not show.
            let next = screen.pose(at: start + 1).zoom
            #expect(abs(next - zoom) < most)
            zoom = next
        }
        screen.pinch(.moves(9), at: start + 1)
        #expect(screen.scale(at: start + 1).width == ends[1])
    }

    @Test(arguments: [
        (Place.Open.hours(.week), 0.7, Period.Unit.week), (.hours(.week), 0.6, .year),
        (.hours(.month), 0.7, .month), (.hours(.month), 0.6, .year), (.hours(.month), 3, .month),
        (.hours(.year), 1.4, .year), (.hours(.year), 1.7, .week),
        (.attendance(.month), 0.7, .month), (.attendance(.week), 0.6, .year),
    ])
    func `they end at the nearest length of time, for which an open month counts as weeks`(
        open: Place.Open,
        factor: Double,
        unit: Period.Unit,
    ) {
        // Here a week is 48 wide and in a year 20.2, so halfway is a factor of 0.65 or 1.54.
        var screen = screen(1_120, open)
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(factor), at: start + 0.2)
        let before = screen.scale(at: start + 0.2).width
        screen.pinch(.ends, at: start + 0.2)
        #expect(abs(screen.scale(at: start + 0.2).width - before) < 1e-9)
        #expect(screen.place.unit == unit && screen.rests(soonAfter: start))
    }

    @Test
    func `nothing of a month is seen while they lead from a week to a year and back`() {
        for open in [Place.Open.hours(.week), .hours(.year)] {
            var screen = screen(1_120, open)
            screen.pinch(.begins, at: start)
            for step in 1...30 {
                let factor = exp((open == .hours(.year) ? 0.03 : -0.03) * Double(step))
                screen.pinch(.moves(factor), at: start + Double(step) / 30)
                #expect(screen.pose(at: start + Double(step) / 30).oneMonth == 0)
            }
        }
    }

    @Test(arguments: opens, [0.68, 1.3])
    func `the strip keeps its week however unevenly they move, and does not run on`(
        open: Place.Open,
        factor: Double,
    ) {
        var screen = screen(1_120, open)
        let place = screen.place
        screen.scroll(.touched(0, finger: Spot(left: 300, top: 600)), at: start)
        screen.pinch(.begins, at: start)
        let week = screen.pose(at: start).week
        for step in 1...20 {
            screen.scroll(.moved(9 * Double(step)), at: start)
            screen.pinch(.moves(pow(factor, Double(step) / 20)), at: start)
            #expect(screen.pose(at: start).week == week)
        }
        screen.pinch(.ends, at: start)
        screen.scroll(.lifted, at: start)
        #expect(screen.landing(near: 540, at: start) == 180)
        screen.scroll(.rested, at: start)
        #expect(screen.place == place && screen.rests(soonAfter: start))
    }

    @Test(arguments: [0.05, 0.12, 0.2, 0.3])
    func `fingers that come on the way to a month take it where it is`(after: Double) {
        for open in [Place.Open.hours(.month), .hours(.week)] {
            var screen = screen(1_120, open == .hours(.week) ? .hours(.month) : .hours(.week))
            screen.take(open == .hours(.week) ? .frame(.week) : .tap(open), at: start)
            let seen = screen.pose(at: start + after)
            screen.pinch(.begins, at: start + after)
            screen.pinch(.moves(1), at: start + after)
            #expect(abs(screen.pose(at: start + after).zoom - seen.zoom) < 1e-6)
            screen.pinch(.moves(0.97), at: start + after)
            #expect(abs(screen.pose(at: start + after).zoom - seen.zoom) < 0.3)
            screen.pinch(.ends, at: start + after)
            #expect(screen.place.unit == open.unit && screen.rests(soonAfter: start + after))
        }
    }
}
