import HoursCore
import Testing

@Suite("The days that a reading covers")
struct DaysToReadTests {
    /// Days around both ends of a year and of a leap year, and in between.
    private static let someDays = [
        Day(27, in: Month(12, of: 2_026)), .newYearsEve, .newYear, Day(4, in: .january2027),
        .monday,
        Day(1, in: Month(7, of: 2_027)), Day(31, in: Month(12, of: 2_027)),
        Day(29, in: Month(2, of: 2_028)), Day(31, in: Month(12, of: 2_028)),
    ]

    private static func years(_ first: Int, _ last: Int) -> ClosedRange<Day> {
        Month(1, of: first).first...Month(12, of: last).days.upperBound
    }

    /// Returns whether each of the days lies in one of the ranges.
    private static func covers(_ ranges: [ClosedRange<Day>], _ days: ClosedRange<Day>) -> Bool {
        days.allSatisfy { day in ranges.contains { $0.contains(day) } }
    }

    @Test
    func `the current week needs this year, the one before and the one after`() {
        let week = Period(.week, containing: .monday)
        #expect(week.daysToRead(today: .monday) == [Self.years(2_026, 2_028)])
    }

    @Test
    func `another year is read with the years around it, each day once`() {
        let ranges = [2_030, 2_029, 2_024, 2_028, 2_026]
            .map { year in
                Period(.year, containing: Month(1, of: year).first).daysToRead(today: .monday)
            }
        #expect(
            ranges == [
                [Self.years(2_026, 2_028), Self.years(2_029, 2_031)],
                [Self.years(2_026, 2_028), Self.years(2_029, 2_030)],
                [Self.years(2_023, 2_025), Self.years(2_026, 2_028)],
                [Self.years(2_026, 2_028), Self.years(2_029, 2_029)],
                [Self.years(2_025, 2_025), Self.years(2_026, 2_028)],
            ]
        )
    }

    @Test(arguments: Period.Unit.allCases, someDays)
    func `the neighbours and the other lengths are there already`(unit: Period.Unit, day: Day) {
        let period = Period(unit, containing: day)
        let ranges = period.daysToRead(today: Day(1, in: Month(6, of: 2_035)))
        for step in [-1, 0, 1] {
            #expect(Self.covers(ranges, period.advanced(by: step).days))
        }
        for other in Period.Unit.allCases {
            #expect(Self.covers(ranges, Period(other, containing: day).days))
        }
    }

    @Test(arguments: Period.Unit.allCases, someDays)
    func `whatever is on display, all that the way back to today needs is there`(
        unit: Period.Unit,
        today: Day,
    ) {
        let back = Period(unit, containing: today).daysToRead(today: today)
        for year in 2_020...2_035 {
            let shown = Period(.month, containing: Month(1, of: year).first)
            let ranges = shown.daysToRead(today: today)
            #expect(back.allSatisfy { Self.covers(ranges, $0) })
        }
    }

    @Test(arguments: Period.Unit.allCases)
    func `there are at most two ranges, in order and each short enough for EventKit`(
        unit: Period.Unit
    ) {
        for day in Self.years(2_022, 2_032) {
            let ranges = Period(unit, containing: day).daysToRead(today: .monday)
            #expect(ranges.count <= 2)
            #expect(ranges.allSatisfy { $0.count <= 1_096 })
            #expect(ranges.count < 2 || ranges[0].upperBound < ranges[1].lowerBound)
        }
    }
}
