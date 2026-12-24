import HoursCore
import HoursDevice
import Testing

@Suite("The days that a reading covers")
struct DaysToReadTests {
    @Test
    func `a week inside a year needs this year and the one before`() {
        let week = Period(.week, containing: Day(1, in: .april2027))
        let first = Day(1, in: Month(1, of: 2_026))
        #expect(week.daysToRead == first...Day(31, in: Month(12, of: 2_027)))
    }

    @Test(arguments: Period.Unit.allCases, [Day.monday, Day(1, in: .january2027)])
    func `the neighbours and the other lengths are there already`(unit: Period.Unit, day: Day) {
        let period = Period(unit, containing: day)
        for step in [-1, 0, 1] {
            let days = period.advanced(by: step).days
            #expect(period.daysToRead.contains(days.lowerBound))
            #expect(period.daysToRead.contains(days.upperBound))
        }
        for other in Period.Unit.allCases {
            let days = Period(other, containing: day).days
            #expect(period.daysToRead.contains(days.lowerBound))
            #expect(period.daysToRead.contains(days.upperBound))
        }
    }

    @Test(arguments: Period.Unit.allCases)
    func `the days are at most four years, for which EventKit answers in full`(unit: Period.Unit) {
        for day in Day(1, in: Month(1, of: 2_026))...Day(31, in: Month(12, of: 2_032)) {
            #expect(Period(unit, containing: day).daysToRead.count <= 1_461)
        }
    }
}
