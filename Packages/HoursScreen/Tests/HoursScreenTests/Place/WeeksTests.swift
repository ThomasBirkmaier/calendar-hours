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

    @Test(arguments: units)
    func `where the person comes there stands today or the first Thursday`(unit: Period.Unit) {
        for today in Day.weekdays {
            let period = Period(unit, containing: today)
            #expect(Weeks.anchor(of: period, today: today) == today)
            let next = period.advanced(by: 1)
            let thursday = next.days.first { $0.weekday == .thursday }
            #expect(Weeks.anchor(of: next, today: today) == thursday)
        }
    }

    @Test
    func `the first week of a month is the one with its first Thursday`() {
        for month in Month(1, of: 2_026)...Month(12, of: 2_036) {
            let thursday = Weeks.thursday(of: Weeks.first(of: month))
            #expect(thursday.month == month && thursday.numberInMonth <= 7)
        }
    }
}
