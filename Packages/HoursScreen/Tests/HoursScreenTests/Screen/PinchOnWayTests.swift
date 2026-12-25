import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Two fingers that come while the strip is on the way from a few weeks to a year.
///
/// There a week narrows evenly, whatever width it has in a quarter, and with fingers the quarter
/// counts. The one must not turn into the other below them.
struct PinchOnWayTests {
    private static func screen(_ width: Double) -> Screen {
        var screen = Screen(
            .none(on: Day(14, 10, 2_026)),
            room: Room(size: Size(width: width, height: 860)),
        )
        screen.take(.tap(.hours(.year)), at: start)
        return screen
    }

    @Test(arguments: [440.0, 1_280], [0.08, 0.15, 0.3])
    func `a week keeps its width as long as the fingers do not move`(width: Double, after: Double) {
        var screen = Self.screen(width)
        let touch = start + after
        let seen = screen.scale(at: touch).width
        screen.pinch(.begins, at: touch)
        let widths = [0, 0.05, 0.2, 1].map { screen.scale(at: touch + $0).width }
        #expect(widths.allSatisfy { abs($0 - seen) < 1e-9 })
    }

    @Test(arguments: [440.0, 1_280])
    func `a week is as wide as the fingers make it, and nothing jumps when they move again`(
        width: Double
    ) {
        var screen = Self.screen(width)
        let touch = start + 0.12
        let seen = screen.scale(at: touch).width
        screen.pinch(.begins, at: touch)
        for step in 1...20 {
            let moment = touch + Double(step) * 0.05
            let factor = 1 + Double(step) * 0.01
            let zoom = screen.pose(at: moment).zoom
            screen.pinch(.moves(factor), at: moment)
            #expect(abs(screen.scale(at: moment).width - seen * factor) < 1e-9)
            #expect(abs(screen.pose(at: moment).zoom - zoom) < 0.05)
        }
    }

    @Test(arguments: [0.3, 0.45, 0.6], [402.0, 440, 1_280])
    func `fingers that have reached a whole year lead a week back at its width`(
        after: Double,
        width: Double,
    ) {
        var screen = Self.screen(width)
        let touch = start + after
        let seen = screen.scale(at: touch).width
        screen.pinch(.begins, at: touch)
        screen.pinch(.moves(0.5), at: touch)
        #expect(screen.pose(at: touch).zoom == Pose.zooms.upperBound)
        for factor in [1.2, 1.5, 2] {
            screen.pinch(.moves(factor), at: touch)
            #expect(abs(screen.scale(at: touch).width - seen * factor) < 1e-9)
        }
    }

    @Test(arguments: [440.0, 1_280], [0.5, 1, 1.6])
    func `a week goes evenly to its width at rest when they leave`(width: Double, factor: Double) {
        var screen = Self.screen(width)
        let touch = start + 0.12
        screen.pinch(.begins, at: touch)
        screen.pinch(.moves(factor), at: touch)
        let before = screen.scale(at: touch).width
        screen.pinch(.ends, at: touch)
        #expect(abs(screen.scale(at: touch).width - before) < 1e-9)
        #expect(screen.rests(soonAfter: touch))
        let rest = StripScale(Pose(at: screen.place), width: width).width
        #expect(abs(screen.scale(at: touch + 4).width - rest) < 1e-6)
    }

    @Test
    func `a month that is tapped on the way to a year comes without a jump`() {
        var screen = Self.screen(1_280)
        let tap = start + 0.12
        let before = screen.scale(at: tap).width
        screen.take(.tap(.hours(.month)), at: tap)
        #expect(abs(screen.scale(at: tap).width - before) < 1e-9)
        #expect(screen.rests(soonAfter: tap))
    }
}
