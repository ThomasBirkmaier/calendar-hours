import HoursCore
import Testing

@testable import HoursScreen

/// The titles of work: what opens them, what lies behind them and how the picture stands meanwhile.
struct WorkPlaceTests {
    private static let training = CalendarID("Training")

    private var scenario = Scenario()

    init() { scenario.addOther("Training", 18..<20, on: scenario.today) }

    /// Returns a screen on which some things have been tapped.
    private func screen(after taps: Place.Open...) -> Screen {
        var screen = Screen.on(scenario.today)
        for tap in taps { screen.take(.tap(tap), at: start) }
        return screen
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `a step back leads to the list, or to the hours that lay behind it`(unit: Period.Unit) {
        let work = Place.Open.work(unit)
        let lists = [
            (screen(after: .hours(unit), work), Place.Open.hours(unit)),
            (screen(after: .others(unit), work), .others(unit)),
        ]
        for (open, behind) in lists {
            #expect(open.place.open == work && open.place.unit == unit)
            for step in [Step.tap(work), .back] {
                var closed = open
                closed.take(step, at: start)
                #expect(closed.place.open == behind)
            }
        }
    }

    @Test
    mutating func `the list marks nothing once the calendar from which it came has gone`() {
        scenario.addOther("Family", 18..<20, on: scenario.today)
        var screen = screen(after: .other(Self.training, .month), .others(.month))
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.calendarOnStrip == Self.training)
        scenario.removeCalendar("Training")
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .others(.month) && screen.place.calendarOnStrip == nil)
    }

    @Test
    func `the work and a calendar take the place of each other`() {
        let calendar = Place.Open.other(Self.training, .month)
        var screen = screen(after: .others(.month), calendar, .work(.month))
        #expect(screen.place.open == .work(.month) && screen.place.hasList)
        screen.take(.tap(calendar), at: start)
        #expect(screen.place.open == calendar)
        screen.take(.back, at: start)
        #expect(screen.place.open == .others(.month))
    }

    @Test
    func `the work goes over to a year, a month and a week, and closes there`() {
        var screen = screen(after: .work(.month))
        for unit in [Period.Unit.year, .month, .week] {
            screen.take(.frame(unit), at: start)
            #expect(screen.place.open == .work(unit) && screen.place.day == scenario.today)
        }
        screen.take(.tap(.work(.week)), at: start)
        #expect(screen.place == Place(today: scenario.today))
    }

    @Test
    func `the list marks the work, and nothing but its hours stands on the strip`() {
        let place = screen(after: .work(.month), .others(.month)).place
        #expect(place.open == .others(.month) && place.marked == .work)
        #expect(place.calendarOnStrip == nil)
    }

    @Test
    func `the settings lie above the work, which is open again after them`() {
        let before = screen(after: .hours(.month), .work(.month)).place
        var place = before
        place.tap(.settings(nil), home: scenario.today)
        #expect(place.open == .settings(nil) && place.below == .work(.month))
        place.goBack(home: scenario.today)
        #expect(place == before)
    }

    @Test
    mutating func `the end of days on site leaves it open`() {
        var screen = screen(after: .work(.month))
        scenario.assign(nil, to: Scenario.commute)
        screen.follow(scenario.facts, at: start)
        #expect(screen.place.open == .work(.month) && !screen.place.countsDaysOnSite)
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `a missing work calendar closes it, and its period stays`(unit: Period.Unit) {
        scenario.assign(.work, to: "Second office")
        scenario.calendars.append("Second office")
        var (open, below) = (
            screen(after: .work(unit)), screen(after: .work(unit), .settings(nil)),
        )
        open.follow(scenario.facts, at: start)
        #expect(open.place.open == .work(unit))
        scenario.removeCalendar("Second office")
        // Nothing is known at this moment, so nothing closes.
        open.follow(scenario.unread, at: start)
        #expect(open.place.open == .work(unit))
        open.follow(scenario.facts, at: start)
        #expect(open.place.open == .hours(unit) && open.place.day == scenario.today)
        below.follow(scenario.facts, at: start)
        #expect(below.place.open == .settings(nil) && below.place.below == .hours(unit))
    }

    @Test
    mutating func `a missing calendar for days off leaves it open`() {
        var screen = screen(after: .work(.month))
        scenario.removeCalendar(Scenario.vacation)
        screen.follow(scenario.facts, at: start)
        #expect(scenario.facts.cause != nil && screen.place.open == .work(.month))
    }

    @Test(arguments: [756.0, 1_120])
    func `a wide window reads the hours, and the work is open again in a narrow one`(
        width: Double
    ) {
        var screen = screen(after: .hours(.month), .work(.month))
        screen.adapt(to: .window(width), at: start)
        #expect(screen.place.open(in: screen.room.arrangement) == .hours(.month))
        let wide = screen
        screen.adapt(to: .window(440), at: start)
        #expect(screen.place.open == .work(.month))
        // One step is seen there: it closes the hours of the month with all behind them.
        for step in [Step.back, .tap(.hours(.month))] {
            var closed = wide
            closed.take(step, at: start)
            #expect(closed.place.open == nil)
        }
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `the strip keeps the work and makes room for the titles`(unit: Period.Unit) {
        let (work, hours) = (Pose.resting(.work(unit)), Pose.resting(.hours(unit)))
        #expect(work == hours.with(.events, 1))
        #expect(work.shownCalendar == nil && hours.events == 0)
        let room = Room(size: Size(width: 402, height: 778))
        // The time with the commute has no room meanwhile, with and without days on site.
        for onSite in [1.0, 0] {
            let titles = Pose(events: 1).with(.onSite, onSite)
            #expect(room.heights(work.with(.onSite, onSite)) == room.heights(titles))
        }
        #expect(room.frames(work).count == room.frames(hours).count)
    }
}
