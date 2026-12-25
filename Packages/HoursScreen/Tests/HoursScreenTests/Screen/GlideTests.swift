import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The glide of the strip into the present week at the start.
struct GlideTests {
    private static let today = Day(14, 10, 2_026)

    /// A picture whose longest week needs more than all heights at the start.
    private let picture = StripPicture(
        [Weeks.number(of: today): WeekColumn.of([(48, .home)])],
        today: today,
        formats: .british,
    )

    /// Returns a screen that gets its first picture now, after some steps.
    private func first(after steps: Step...) -> Screen {
        var screen = Screen.on()
        for step in steps { screen.take(step, at: start - 9) }
        screen.fit(picture, at: start)
        return screen
    }

    @Test
    func `the strip comes from the week before, and the figures are already those of this week`() {
        let screen = first()
        let week = Double(Weeks.number(of: screen.today))
        #expect(screen.pose(at: start).week == week - 1)
        #expect(abs(screen.motion.pose(at: start + 0.15).week - week + 0.28) < 0.02)
        #expect(abs(screen.pose(at: start + 0.37).week - week) < 0.05)
        let days = (0..<60).map { screen.day(at: start + Double($0) * frame) }
        #expect(Set(days) == [screen.today])
        #expect(screen.pose(at: start + 1) == Pose(at: screen.place, hours: 48))
    }

    /// The line follows 1 − (1 − t / 0.42)³ as closely as a spring can.
    @Test
    func `the line of the week fills from the left, fast at first`() {
        let screen = first()
        for (time, part) in [(0, 0), (0.1, 0.56), (0.2, 0.86), (0.3, 0.98), (0.42, 1)] {
            #expect(abs(screen.pose(at: start + time).filling - part) < 0.05)
        }
        #expect(abs(screen.pose(at: start + 0.15).filling - 0.77) < 0.02)
    }

    @Test
    func `a finger ends the glide, and the line of the week fills to its end`() {
        var screen = first()
        let seen = screen.pose(at: start + 0.05)
        screen.scroll(.touched(0), at: start + 0.05)
        #expect(abs(screen.pose(at: start + 0.05).week - seen.week) < 1e-9)
        #expect(screen.tellsOfWeekUnderCursor(at: start + 0.05))
        #expect(screen.pose(at: start + 0.05).filling == seen.filling)
        #expect(screen.pose(at: start + 1).filling == 1)
    }

    @Test
    func `only the first picture and only a screen at rest lets the strip glide`() {
        for screen in [first(after: .tap(.hours(.month))), first(after: .move(2))] {
            #expect(screen.pose(at: start) == Pose(at: screen.place, hours: 48))
        }
        var later = first()
        later.fit(picture, at: start + 5)
        #expect(later.pose(at: start + 5) == Pose(at: later.place, hours: 48))
        var calm = Screen.on()
        calm.reducesMotion = true
        calm.fit(picture, at: start)
        #expect(calm.pose(at: start) == Pose(at: calm.place, hours: 48))
        // Nor does it glide under a finger that is there before the picture.
        var held = Screen.on()
        held.scroll(.touched(0), at: start - 1)
        held.fit(picture, at: start)
        #expect(held.pose(at: start) == Pose(at: held.place, hours: 48))
        #expect(held.tellsOfWeekUnderCursor(at: start))
    }
}
