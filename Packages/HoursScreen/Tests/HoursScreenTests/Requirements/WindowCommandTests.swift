import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the commands of the menu bar do on a Mac, whatever width the window has.
struct WindowCommandTests {
    private static let training = CalendarID("Training")
    private static let widths = [440.0, 756, 1_120]

    /// Wednesday, 13 January 2027.
    private let today = Day(13, 1, 2_027)

    /// Returns a screen after some commands.
    private func screen(_ width: Double, after steps: Step...) -> Screen {
        var screen = Screen.on(today)
        screen.adapt(to: .window(width), at: start)
        for step in steps { screen.take(step, at: start) }
        return screen
    }

    /// Returns whether the hours of a period are open.
    private func shows(_ screen: Screen, _ unit: Period.Unit, of day: Day) -> Bool {
        screen.place.open == .hours(unit)
            && screen.period(unit, at: screen.restsFrom(at: start))
                == Period(unit, containing: day)
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-jpsf] the next week comes`(width: Double) {
        let screen = screen(width, after: .move(1))
        #expect(screen.place.open == nil && screen.today == today)
        let week = screen.period(.week, at: screen.restsFrom(at: start))
        #expect(week.days == Day(18, 1, 2_027)...Day(24, 1, 2_027))
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-f0sf] an open month gives way to the one before`(width: Double) {
        let screen = screen(width, after: .tap(.hours(.month)), .move(-1))
        #expect(shows(screen, .month, of: Day(1, 12, 2_026)))
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-w2g4] an open year gives way to the next one`(width: Double) {
        let screen = screen(width, after: .tap(.hours(.year)), .move(1))
        #expect(shows(screen, .year, of: Day(1, 1, 2_028)))
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-m3md] the hours of the year open`(width: Double) {
        #expect(shows(screen(width, after: .frame(.year)), .year, of: today))
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-fyc7] the hours of the month open`(width: Double) {
        #expect(shows(screen(width, after: .frame(.month)), .month, of: today))
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-tcmz] the hours of a month close for those of the week`(
        width: Double
    ) {
        let screen = screen(width, after: .tap(.hours(.month)), .frame(.week))
        #expect(screen.place.open == nil && screen.place.day == today)
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-ftjv] an open rate goes on to that of the month`(width: Double) {
        let screen = screen(width, after: .tap(.attendance(.week)), .frame(.month))
        #expect(screen.place.open == .attendance(.month))
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-zr8n] an open calendar goes on to its hours in the year`(
        width: Double
    ) {
        let screen = screen(width, after: .tap(.other(Self.training, .week)), .frame(.year))
        #expect(screen.place.open == .other(Self.training, .year))
    }

    @Test
    func `[SR-93d00e07a1fa/AK-b9p4] the titles of the work go on to the year`() {
        let year = screen(440, after: .tap(.work(.month)), .frame(.year))
        #expect(year.place.open == .work(.year) && year.place.day == today)
        #expect(screen(440, after: .tap(.work(.year)), .frame(.month)).place.open == .work(.month))
    }

    @Test
    func `[SR-93d00e07a1fa/AK-vcvj] the titles of the work go on to the week`() {
        let week = screen(440, after: .tap(.work(.month)), .frame(.week))
        #expect(week.place.open == .work(.week) && week.place.day == today)
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-x92f] the current week comes back`(width: Double) {
        let screen = screen(width, after: .move(-3), .today)
        #expect(screen.day(at: screen.restsFrom(at: start)) == today)
    }

    @Test(arguments: [Period.Unit.week, .month])
    func `[SR-93d00e07a1fa/AK-d4qq] [SR-93d00e07a1fa/AK-thj9] the rate of the period opens`(
        unit: Period.Unit
    ) {
        for width in Self.widths {
            var screen = screen(width, after: .frame(unit))
            screen.take(.tap(.attendance(screen.place.unit)), at: start)
            #expect(screen.place.open == .attendance(unit) && screen.place.day == today)
        }
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-m4z7] an open rate closes`(width: Double) {
        let rate = Step.tap(.attendance(.month))
        #expect(screen(width, after: rate, rate).place.open == nil)
    }

    @Test(arguments: widths)
    func `[SR-93d00e07a1fa/AK-gb46] [SR-93d00e07a1fa/AK-vcst] a calendar opens and closes`(
        width: Double
    ) {
        let calendar = Step.tap(.other(Self.training, .week))
        #expect(screen(width, after: calendar).place.open == .other(Self.training, .week))
        #expect(screen(width, after: calendar, calendar).place.open == nil)
    }
}
