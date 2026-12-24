import HoursCore
import Testing

@testable import HoursScreen

struct StepTests {
    private static let units = Period.Unit.allCases

    @Test
    func `the month and the year beside the week of today are those of today`() {
        for today in Day.weekdays {
            let screen = Screen(today: today)
            let periods = Self.units.map { screen.place.period($0) }
            #expect(periods == Self.units.map { Period($0, containing: today) })
        }
    }

    @Test(arguments: units)
    func `a day that is opened keeps its month and its year`(unit: Period.Unit) {
        for day in Day.weekdays {
            var screen = Screen(today: Day(14, 10, 2_026))
            screen.take(.tap(.attendance(unit)))
            screen.take(.day(day))
            #expect(screen.place.showsDay && screen.place.day == day)
        }
    }

    @Test
    func `the events of a day go with a second tap and with the day`() {
        var screen = Screen(today: Day(14, 10, 2_026))
        screen.take(.day(screen.today))
        screen.take(.day(screen.today))
        #expect(!screen.place.showsDay)
        for step in [Step.visit(week: 1_300), .today, .move(1)] {
            screen.take(.day(Day(12, 10, 2_026)))
            screen.take(step)
            #expect(!screen.place.showsDay)
        }
        // The week of the day itself is no other place.
        screen.take(.day(screen.today))
        screen.take(.visit(week: Weeks.number(of: screen.today)))
        #expect(screen.place.showsDay)
    }

    @Test
    func `a step back closes what a tap has opened`() {
        var screen = Screen(today: Day(14, 10, 2_026))
        screen.take(.tap(.settings(.goal)))
        screen.take(.back)
        #expect(screen.place.open == .settings(nil))
    }

    @Test
    func `the way to today ends in the month of today, even from the same week`() {
        var screen = Screen(today: Day(1, 1, 2_027))
        screen.take(.day(Day(28, 12, 2_026)))
        screen.take(.today)
        #expect(screen.place == Place(today: screen.today))
    }

    @Test(arguments: [2_026, 2_027, 2_028])
    func `a year stays on show in its first and in its last week`(number: Int) {
        // The Thursday of the first week of 2027 lies in 2026.
        let year = Period(.year, containing: Day(1, 6, number))
        let weeks = Weeks.touching(year)
        var screen = Screen(today: Day(1, 6, number))
        screen.take(.tap(.hours(.year)))
        for week in [weeks.lowerBound, weeks.upperBound] {
            screen.take(.visit(week: week))
            #expect(screen.place.period(.year) == year)
            #expect(Weeks.number(of: screen.place.day) == week)
        }
    }

    @Test
    func `midnight changes today and not the place, a return on another day changes both`() {
        var screen = Screen(today: Day(14, 10, 2_026))
        screen.take(.tap(.hours(.month)))
        screen.comeBack(on: screen.today)
        let place = screen.place
        screen.today = screen.today.advanced(by: 1)
        #expect(screen.place == place)
        let later = screen.today.advanced(by: 5)
        screen.comeBack(on: later)
        #expect(screen.place == Place(today: later))
    }
}
