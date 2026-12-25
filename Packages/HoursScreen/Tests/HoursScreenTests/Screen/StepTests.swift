import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct StepTests {
    private static let units = Period.Unit.allCases

    @Test
    func `the month and the year beside the week of today are those of today`() {
        for today in Day.weekdays {
            let screen = Screen.on(today)
            let periods = Self.units.map { screen.period($0, at: start) }
            #expect(periods == Self.units.map { Period($0, containing: today) })
        }
    }

    @Test(arguments: units)
    func `a day that is opened leaves the month and the year to its week`(unit: Period.Unit) {
        for day in Day.weekdays {
            var screen = Screen.on()
            screen.take(.tap(.attendance(unit)), at: start)
            screen.take(.visit(week: Weeks.number(of: day)), at: start)
            let week = screen.place.day
            screen.take(.day(day), at: start)
            #expect(screen.place.shownDay == day && screen.place.day == week)
        }
    }

    @Test
    func `the hours of a week show its own month, whatever month or year led there`() {
        let newYear = Day(1, 1, 2_027)
        for steps in [
            [Step.tap(.attendance(.month)), .hours(newYear)],
            [.tap(.hours(.year)), .visit(week: Weeks.number(of: newYear)), .back],
            [.day(newYear), .tap(.hours(.week))],
        ] {
            var screen = Screen.on(Day(13, 1, 2_027))
            for step in steps { screen.take(step, at: start) }
            #expect(screen.place.day == Day(31, 12, 2_026) && screen.rests(soonAfter: start))
        }
    }

    @Test
    func `the events of a day go with a second tap and with the day`() {
        var screen = Screen.on()
        screen.take(.day(screen.today), at: start)
        screen.take(.day(screen.today), at: start)
        #expect(screen.place.shownDay == nil)
        for step in [Step.visit(week: 1_300), .today, .move(1)] {
            screen.take(.day(Day(12, 10, 2_026)), at: start)
            screen.take(step, at: start)
            #expect(screen.place.shownDay == nil)
        }
        // The week of the day itself is no other place.
        screen.take(.day(screen.today), at: start)
        screen.take(.visit(week: Weeks.number(of: screen.today)), at: start)
        #expect(screen.place.shownDay == screen.today)
    }

    @Test
    func `the way to today ends in the month of today, even from the same week`() {
        var screen = Screen.on(Day(1, 1, 2_027))
        screen.take(.day(Day(28, 12, 2_026)), at: start)
        screen.take(.today, at: start)
        #expect(screen.place == Place(today: screen.today))
    }

    @Test
    func `everything opens and closes on its way to where the place wants it`() {
        var screen = Screen.on()
        for open in [Place.Open.hours(.week), .attendance(.month), .settings(nil)] {
            screen.take(.tap(open), at: start)
            #expect(screen.place.open == open && screen.rests(soonAfter: start))
            #expect(screen.pose(at: start + 0.02) != screen.pose(at: start + 0.04))
        }
        for open in [Place.Open.attendance(.month), nil] {
            screen.take(.back, at: start)
            #expect(screen.place.open == open && screen.rests(soonAfter: start))
        }
    }

    @Test
    func `the rules lie above what is open and go with every other step`() {
        var screen = Screen.on()
        for step in [Step.tap(.settings(.goal)), .day(screen.today)] {
            screen.take(step, at: start)
            let below = screen
            screen.take(.rules, at: start)
            #expect(screen.place.showsRules && screen.place.open == below.place.open)
            for closing in [Step.rules, .back] {
                var closed = screen
                closed.take(closing, at: start)
                #expect(closed == below)
            }
            screen = below
        }
        for step in [Step.tap(.hours(.week)), .move(1), .today, .visit(week: 0)] {
            screen.take(.rules, at: start)
            screen.take(step, at: start)
            #expect(!screen.place.showsRules)
        }
    }

    /// The times are those of the design, measured until 2 % of the way are left.
    @Test(
        arguments: zip(
            [.hours(.week), .attendance(.week), .settings(nil), .hours(.month)] as [Place.Open],
            [(.opening, 0.57), (.share, 0.36), (.settings, 0.47), (.zoom, 0.40)]
                as [(Pose.Part, Double)],
        )
    )
    func `what opens takes its time`(open: Place.Open, way: (part: Pose.Part, seconds: Double)) {
        var screen = Screen.on()
        screen.take(.tap(open), at: start)
        let seconds = stride(from: 0, through: 2, by: 0.001)
            .first { screen.pose(at: start + $0)[way.part] > 0.98 }
        #expect(abs((seconds ?? 0) - way.seconds) < 0.01)
    }

    @Test
    func `the strip shows days while the attendance is read, otherwise hours`() {
        for open in [Place.Open.attendance(.week), .remaining, .hours(.month)] {
            var screen = Screen.on()
            screen.take(.tap(open), at: start)
            let isShare = [.attendance(.week), .remaining].contains(open)
            #expect(screen.pose(at: screen.restsFrom(at: start)).share == (isShare ? 1 : 0))
        }
    }

    @Test(arguments: [2_026, 2_027, 2_028])
    func `a year stays on show in its first and in its last week`(number: Int) {
        // The Thursday of the first week of 2027 lies in 2026.
        let year = Period(.year, containing: Day(1, 6, number))
        let weeks = Weeks.touching(year)
        var screen = Screen.on(Day(1, 6, number))
        screen.take(.tap(.hours(.year)), at: start - 9)
        for week in [weeks.lowerBound, weeks.upperBound] {
            screen.take(.visit(week: week), at: start)
            #expect(screen.place.period(.year) == year)
            #expect(Weeks.number(of: screen.place.day) == week)
        }
    }

    @Test
    func `another year replaces the one that is seen, but not a strip that still runs`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.take(.move(1), at: start)
        #expect(screen.pose(at: start) == Pose(at: screen.place))
        screen.take(.tap(.hours(.year)), at: start + 9)
        screen.take(.visit(week: Weeks.number(of: screen.today)), at: start + 18)
        let seen = screen.pose(at: start + 18.1).week
        screen.take(.tap(.hours(.year)), at: start + 18.1)
        #expect(screen.pose(at: start + 18.1).week == seen)
        #expect(screen.tellsOfWeekUnderCursor(at: start + 18.1))
        #expect(screen.rests(soonAfter: start + 18.1))
    }

    @Test
    func `a strip on its way into a year stays on its way whatever else is touched`() {
        var screen = Screen.on()
        screen.take(.visit(week: 700), at: start)
        screen.take(.tap(.hours(.year)), at: start)
        let moment = start + 0.4
        let seen = screen.pose(at: moment)
        #expect(seen.unit == .year && seen.week > 750)
        screen.take(.tap(.settings(nil)), at: moment)
        #expect(screen.pose(at: moment).week == seen.week)
        #expect(screen.rests(soonAfter: moment))
    }

    @Test
    func `the first day of a month is in the new month from midnight on`() {
        var screen = Screen.on(Day(31, 10, 2_026))
        screen.today = Day(1, 11, 2_026)
        #expect(screen.period(.month, at: start).days == Month(11, of: 2_026).days)
        screen.today = Day(2, 11, 2_026)
        #expect(screen.day(at: start) == Day(29, 10, 2_026))
    }

    @Test
    func `midnight changes today and not the place, a return on another day changes both`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.month)), at: start)
        screen.scroll(.touched(0), at: start)
        let place = screen.place
        screen.today = screen.today.advanced(by: 1)
        #expect(screen.place == place)
        let later = screen.today.advanced(by: 5)
        screen.comeBack(on: later, at: start)
        #expect(screen.place == Place(today: later))
        // Nothing runs, and no finger holds anything any more.
        #expect(screen == Screen.on(later))
    }

    @Test
    func `a return on the same day finds nothing between two places`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.month)), at: start - 9)
        // The system has not reported that these fingers have left.
        screen.scroll(.touched(0), at: start)
        screen.scroll(.moved(24), at: start)
        screen.pinch(.begins, at: start)
        screen.pinch(.moves(1.2), at: start)
        let place = screen.place
        screen.comeBack(on: screen.today, at: start + 99)
        #expect(screen.place == place && screen.rests(soonAfter: start + 99))
    }

    @Test
    func `with less motion everything is there at once`() {
        var screen = Screen.on()
        screen.reducesMotion = true
        screen.take(.tap(.attendance(.year)), at: start)
        #expect(screen.pose(at: start) == Pose(at: screen.place))
        #expect(screen.restsFrom(at: start) == .distantPast)
    }
}
