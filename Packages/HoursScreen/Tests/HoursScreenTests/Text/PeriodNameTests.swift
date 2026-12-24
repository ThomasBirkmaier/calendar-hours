import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct PeriodNameTests {
    private let today = Day(14, 10, 2_026)

    private func name(_ unit: Period.Unit, _ day: Day) -> PeriodName {
        PeriodName(
            Period(unit, containing: day),
            today: today,
            format: DateFormat(locale: Locale(identifier: "en_GB")),
        )
    }

    @Test
    func `a week has a number, but that of today is this week`() {
        let week = name(.week, Day(20, 10, 2_026))
        #expect(week.title == "Week 43" && week.dates == "19 – 25 Oct")
        for day in Day(12, 10, 2_026)...Day(18, 10, 2_026) {
            #expect(name(.week, day).title == "This week")
        }
        #expect(name(.week, Day(11, 10, 2_026)).title == "Week 41")
    }

    @Test
    func `a month and a year are named without their dates`() {
        let names = (1...12).map { name(.month, Day(1, $0, 2_026)) }
        #expect(
            names.map(\.title) == [
                "January", "February", "March", "April", "May", "June", "July", "August",
                "September", "October", "November", "December",
            ]
        )
        #expect(names.allSatisfy { $0.dates == nil })
        #expect(name(.year, today).title == "2026" && name(.year, today).dates == nil)
    }

    @Test
    func `the dates of a week are spoken, but not those of a month or a year`() {
        #expect(name(.week, today).spoken == "This week, 12 to 18 October")
        #expect(name(.week, Day(1, 10, 2_026)).spoken == "Week 40, 28 September to 4 October")
        #expect(name(.month, today).spoken == "October")
        #expect(name(.year, today).spoken == "2026")
    }

    /// The numbers that the calendar of the system gives, whose weeks also start on Monday.
    @Test
    func `the numbers of the weeks are those of other calendars`() {
        let calendar = Calendar(identifier: .iso8601)
        let clock = DayClock(timeZone: calendar.timeZone)
        for number in Weeks.number(of: Day(1, 1, 2_010))...Weeks.number(of: Day(31, 12, 2_040)) {
            let monday = Weeks.week(number).days.lowerBound
            guard !Weeks.week(number).days.contains(today) else { continue }
            let known = calendar.component(.weekOfYear, from: clock.start(of: monday))
            #expect(name(.week, monday).title == "Week \(known)")
        }
    }
}
