import Foundation
import HoursCore
import Testing

@Suite("Calendar arithmetic")
struct CalendarArithmeticTests {
    private static let years = 1_999...2_101

    @Test
    func `every day has the month, number and weekday that Foundation gives it`() throws {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = .gmt
        let clock = DayClock(timeZone: .gmt)
        for day in Month(1, of: Self.years.lowerBound).first...Month(12, of: 2_101).days.upperBound
        {
            let date = clock.start(of: day)
            let expected = calendar.dateComponents([.year, .month, .day, .weekday], from: date)
            try #require(day.month.year == expected.year)
            try #require(day.month.numberInYear == expected.month)
            try #require(day.numberInMonth == expected.day)
            try #require((day.weekday.rawValue + 1) % 7 + 1 == expected.weekday)
        }
    }

    @Test
    func `a week runs from Monday to Sunday`() {
        for day in Day.monday ... .sunday {
            #expect(Period(.week, containing: day).days == .monday ... .sunday)
        }
    }

    @Test
    func `periods follow each other without a gap`() {
        for unit in Period.Unit.allCases {
            let period = Period(unit, containing: .monday)
            let next = period.advanced(by: 1)
            #expect(period.days.upperBound.advanced(by: 1) == next.days.lowerBound)
            #expect(next.advanced(by: -1) == period)
        }
    }

    @Test
    func `months count over the turn of the year`() {
        #expect(Month.december2026.advanced(by: 1) == .january2027)
        #expect(Month.december2026.distance(to: .april2027) == 4)
        #expect(Day.monday.distance(to: .friday) == 4)
    }
}
