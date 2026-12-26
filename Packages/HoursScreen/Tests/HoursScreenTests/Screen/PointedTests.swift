import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What a pointer reads on the strip.
struct PointedTests {
    private let day = Day(13, 10, 2_026)

    /// Creates a screen in a window on which something is open and everything rests.
    private func screen(_ open: Place.Open?) -> Screen {
        var screen = Screen.on()
        screen.adapt(to: .window(1_120), at: start - 9)
        if let open { screen.take(.tap(open), at: start - 9) }
        return screen
    }

    /// Returns what the pointer reads over the row of a day in the grid of days.
    private func pointed(_ screen: Screen, _ day: Day, at moment: Date = start) -> Pointed? {
        let scale = screen.scale(at: moment)
        let left = scale.middle(of: Weeks.number(of: day))
        return screen.pointed(at: Spot(left: left, top: scale.level(of: day.weekday)), moment)
    }

    @Test(arguments: [
        nil, Place.Open.hours(.month), .hours(.year), .other(CalendarID("Training"), .week),
    ])
    func `it reads each week but the one in the glass`(open: Place.Open?) {
        let screen = screen(open)
        let next = day.advanced(by: 7)
        #expect(pointed(screen, next) == .week(Weeks.number(of: next)))
        #expect(pointed(screen, day) == nil)
        // Nothing moves and nothing opens by it.
        #expect(screen.unit(at: start) == screen.place.unit)
    }

    @Test(arguments: [Place.Open.attendance(.week), .remaining, .attendance(.year)])
    func `in the grid it reads each day, also in the glass`(open: Place.Open) {
        let screen = screen(open)
        for offset in [-6, 0, 2, 7] {
            let read = day.advanced(by: offset)
            #expect(pointed(screen, read) == .day(read))
        }
        let scale = screen.scale(at: start)
        for top in [scale.frame.top + 1, scale.base + 1] {
            #expect(screen.pointed(at: Spot(left: scale.cursor, top: top), start) == nil)
        }
    }

    @Test
    func `beside a year that stands alone there is nothing to read`() {
        #expect(screen(.hours(.year)).pointed(at: Spot(left: 1, top: 600), start) == nil)
    }

    @Test
    func `it reads nothing while the weeks move, while a hand holds them and below the rules`() {
        let next = day.advanced(by: 7)
        for step in [Step.move(3), .tap(.hours(.year)), .rules] {
            var moved = screen(nil)
            moved.take(step, at: start)
            #expect(pointed(moved, next, at: start + 0.1) == nil)
            #expect((pointed(moved, next, at: start + 3) == nil) == (step == .rules))
        }
        var held = screen(nil)
        held.scroll(.touched(0), at: start)
        #expect(pointed(held, next) == nil)
        held.scroll(.rested, at: start)
        #expect(pointed(held, next) == .week(Weeks.number(of: next)))
    }
}
