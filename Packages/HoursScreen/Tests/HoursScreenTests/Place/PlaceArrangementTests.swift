import HoursCore
import Testing

@testable import HoursScreen

/// What is open and what a tap means where the days of the week always stand.
struct PlaceArrangementTests {
    private static let training = CalendarID("Training")
    private static let units = Period.Unit.allCases

    private let today = Day(14, 10, 2_026)

    /// Returns a screen in a window that has been wide enough for its days from the start.
    private func screen(_ width: Double = 1_120, after steps: [Step] = []) -> Screen {
        var screen = Screen.on(today)
        screen.adapt(to: .window(width), at: start)
        for step in steps { screen.take(step, at: start) }
        return screen
    }

    /// Returns what the person reads.
    private func open(_ screen: Screen) -> Place.Open? {
        screen.place.open(in: screen.room.arrangement)
    }

    @Test(arguments: [756.0, 1_120])
    func `the hours of the week are read as long as nothing else is open`(width: Double) {
        var screen = screen(width)
        #expect(screen.place.open == nil && open(screen) == .hours(.week))
        for other in [
            Place.Open.hours(.month), .hours(.year), .attendance(.week), .remaining,
        ] {
            // The hours of the week lead back from all else, and by themselves do nothing.
            for step in [Step.tap(other), .tap(other), .tap(other), .tap(.hours(.week))] {
                screen.take(step, at: start)
            }
            #expect(screen.place.open == nil)
            screen.take(.tap(.hours(.week)), at: start)
            #expect(screen.place.open == nil && open(screen) == .hours(.week))
        }
    }

    @Test(arguments: [756.0, 1_120])
    func `a calendar stays open for the hours of another length and closes for its own`(
        width: Double
    ) {
        var screen = screen(width, after: [.tap(.other(Self.training, .year))])
        for (hours, next) in [
            (Period.Unit.month, Place.Open.other(Self.training, .month)),
            (.month, .other(Self.training, .week)), (.week, .hours(.week)),
        ] {
            screen.take(.tap(.hours(hours)), at: start)
            #expect(open(screen) == next)
        }
        #expect(screen.place.open == nil)
    }

    @Test
    func `the calendar that a list marks is read in a wide window`() {
        let calendar = Place.Open.other(Self.training, .month)
        var screen = screen(440, after: [.tap(calendar), .tap(.others(.month))])
        screen.adapt(to: .window(1_120), at: start)
        #expect(open(screen) == calendar && screen.rest.calendar == 1 && screen.rest.list == 0)
        screen.take(.tap(calendar), at: start)
        #expect(open(screen) == .hours(.month))
    }

    @Test
    func `a tap closes what is open and Escape does so too`() {
        for target in [Place.Open.hours(.month), .attendance(.year), .other(Self.training, .week)] {
            for step in [Step.tap(target), .back] {
                let before = screen(after: [.tap(target)])
                var closed = before
                closed.take(step, at: start)
                #expect(open(before) == target && closed.place.open?.calendar == nil)
                #expect(![target].contains(open(closed)))
            }
        }
    }

    @Test(arguments: units)
    func `a list that is open in the column is passed over`(unit: Period.Unit) {
        // It has come along from the column, first by itself and then behind one of its calendars.
        for steps in [
            [Step.tap(.others(unit))], [.tap(.others(unit)), .tap(.other(Self.training, unit))],
        ] {
            var screen = screen(440, after: steps)
            let below = screen.place
            screen.adapt(to: .window(756), at: start)
            #expect(screen.place == below)
            if steps.count > 1 { screen.take(.back, at: start) }
            #expect(open(screen) == .hours(unit) && screen.place.open == .others(unit))
            // The next step back is one that is seen, and there is none behind the week.
            screen.take(.back, at: start)
            #expect(open(screen) == .hours(.week))
            #expect(screen.place.open == (unit == .week ? .others(.week) : nil))
        }
    }

    @Test
    func `a week that is open in the column is so again after a wide window`() {
        var screen = screen(440, after: [.tap(.hours(.week))])
        screen.adapt(to: .window(1_120), at: start)
        for step in [Step.back, .tap(.hours(.week)), .today, .move(-1)] {
            screen.take(step, at: start)
            #expect(open(screen) == .hours(.week))
        }
        screen.adapt(to: .window(440), at: start)
        #expect(screen.place.open == .hours(.week) && screen.rest.opening == 1)
        // What has opened meanwhile takes its place, and a day of the grid leads to the bare week.
        for step in [Step.tap(.hours(.month)), .hours(Day(6, 10, 2_026))] {
            screen.adapt(to: .window(1_120), at: start)
            screen.take(step, at: start)
        }
        #expect(screen.place.open == nil && screen.place.day == Day(8, 10, 2_026))
    }

    @Test
    func `the way to the list of all calendars leads to the next ones`() {
        var screen = screen()
        for page in 1...2 {
            screen.take(.tap(.others(.week)), at: start)
            #expect(screen.listPage == page && screen.place.open == nil)
        }
        // A calendar that opens does not turn them back, and another arrangement does.
        screen.take(.tap(.other(Self.training, .week)), at: start)
        #expect(screen.listPage == 2)
        screen.adapt(to: .window(440), at: start)
        #expect(screen.listPage == 0)
        screen.take(.tap(.others(.week)), at: start)
        #expect(screen.place.open == .others(.week) && screen.listPage == 0)
        // Neither takes back a page that was turned, so the list is still the same one.
        #expect(screen.turnedPages == 2)
    }

    @Test
    func `a drag above the strip does nothing`() {
        for axis in [Drag.Axis.across, .down] {
            let before = screen()
            var screen = before
            screen.drag(along: axis, by: -200, speed: -900)
            #expect(screen == before)
        }
    }

    @Test(arguments: [440.0, 1_120])
    func `the strip frames a length and keeps what is open`(width: Double) {
        var screen = screen(width)
        for (step, open) in [
            (Step.frame(.month), Place.Open.hours(.month)), (.frame(.year), .hours(.year)),
            (.tap(.attendance(.year)), .attendance(.year)), (.frame(.week), .attendance(.week)),
            (.frame(.week), .attendance(.week)), (.frame(.month), .attendance(.month)),
            (.tap(.other(Self.training, .month)), .other(Self.training, .month)),
            (.frame(.week), .other(Self.training, .week)),
        ] {
            screen.take(step, at: start)
            #expect(screen.place.open == open && screen.place.day == today)
        }
        for step in [Step.close, .tap(.hours(.month)), .frame(.week)] {
            screen.take(step, at: start)
        }
        #expect(screen.place.open == nil && screen.rests(soonAfter: start))
    }
}
