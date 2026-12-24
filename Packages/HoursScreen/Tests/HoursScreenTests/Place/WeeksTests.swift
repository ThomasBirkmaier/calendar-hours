import HoursCore
import Testing

@testable import HoursScreen

struct WeeksTests {
    private static let units = Period.Unit.allCases

    @Test
    func `the number of a week leads back to the week`() {
        let first = Weeks.number(of: Day(1, 1, 1_999))
        for (index, day) in (Day(28, 12, 1_998)...Day(31, 12, 2_002)).enumerated() {
            #expect(Weeks.number(of: day) == first + index / 7)
            #expect(Weeks.week(Weeks.number(of: day)) == Period(.week, containing: day))
        }
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `the frame of a period holds each of its days`(unit: Period.Unit) {
        for day in Day.weekdays {
            #expect(Weeks.touching(Period(unit, containing: day)).contains(Weeks.number(of: day)))
        }
        let sizes = (2_026...2_425)
            .map { Weeks.touching(Period(unit, containing: Day(1, 2, $0))).count }
        #expect(Set(sizes) == (unit == .month ? [4, 5] : [53, 54]))
    }

    @Test
    func `for a week stands today or its Thursday`() {
        for today in Day.weekdays {
            let week = Weeks.number(of: today)
            #expect(Weeks.anchor(in: week, today: today) == today)
            let next = Period(.week, containing: today).advanced(by: 1)
            let thursday = next.days.first { $0.weekday == .thursday }
            #expect(Weeks.anchor(in: week + 1, today: today) == thursday)
        }
    }

    @Test(arguments: units)
    func `the first week of a period is the one with its first Thursday`(unit: Period.Unit) {
        for month in Month(1, of: 2_026)...Month(12, of: 2_036) {
            let period = Period(unit, containing: month.first)
            let thursday = period.days.first { $0.weekday == .thursday }
            #expect(Weeks.thursday(of: Weeks.first(in: period)) == thursday)
        }
    }

    @Test(arguments: units)
    func `the way to a period leads to today, or to its first Thursday when today lies before it`(
        unit: Period.Unit
    ) {
        for month in Month(1, of: 2_026)...Month(12, of: 2_036) {
            let period = Period(unit, containing: month.first)
            let last = period.days.upperBound
            #expect(Weeks.entry(to: period, today: last) == last)
            let eve = period.days.lowerBound.advanced(by: -1)
            let thursday = Weeks.thursday(of: Weeks.first(in: period))
            #expect(Weeks.entry(to: period, today: eve) == thursday)
        }
    }
}
