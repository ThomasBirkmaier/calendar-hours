import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What a tap on the strip asks for.
struct TapTests {
    private let day = Day(13, 10, 2_026)

    /// Creates a screen on which something is open and everything rests.
    private func screen(_ open: Place.Open?) -> Screen {
        var screen = Screen.on()
        if let open { screen.take(.tap(open), at: start - 9) }
        return screen
    }

    /// Returns the step of a tap on the row of a day in the grid of days.
    private func step(_ screen: Screen, on day: Day) -> Step? {
        let scale = screen.scale(at: start)
        let point = CGPoint(
            x: scale.middle(of: Weeks.number(of: day)),
            y: scale.level(of: day.weekday),
        )
        return screen.tappedStep(at: point, start)
    }

    @Test(arguments: [Place.Open.attendance(.week), .attendance(.month), .remaining])
    func `in the grid of days a tap means the day under the finger`(open: Place.Open) {
        let screen = screen(open)
        for offset in -1...3 {
            let tapped = day.advanced(by: offset)
            #expect(step(screen, on: tapped) == .hours(tapped))
        }
        #expect(step(screen, on: day.advanced(by: 7)) == .hours(day.advanced(by: 7)))
    }

    @Test
    func `in a year the days are too narrow and a tap means a week`() {
        #expect(step(screen(.attendance(.year)), on: day) == .visit(week: Weeks.number(of: day)))
    }

    @Test(arguments: [nil, Place.Open.hours(.month), .others(.week)])
    func `on hours a tap means a week`(open: Place.Open?) {
        #expect(step(screen(open), on: day) == .visit(week: Weeks.number(of: day)))
    }

    @Test
    func `above and below the grid a tap means a week`() {
        let screen = screen(.attendance(.week))
        let scale = screen.scale(at: start)
        for height in [scale.frame.minY + 1, scale.base + 1, scale.base + scale.row + 1] {
            let point = CGPoint(x: scale.cursor, y: height)
            #expect(
                screen.tappedStep(at: point, start) == .visit(week: Weeks.number(of: screen.today))
            )
        }
    }

    @Test
    func `a tap that means no week asks for nothing`() {
        let screen = screen(.attendance(.year))
        #expect(screen.tappedStep(at: CGPoint(x: 1, y: 600), start) == nil)
    }

    @Test
    func `the hours of a day open whatever was open, and nothing closes them`() {
        var screen = screen(.attendance(.month))
        for _ in 0..<2 {
            screen.take(.day(screen.today), at: start)
            screen.take(.hours(day), at: start)
            #expect(screen.place.open == .hours(.week) && screen.place.day == day)
            #expect(!screen.place.showsDay && screen.rests(soonAfter: start))
        }
    }
}
