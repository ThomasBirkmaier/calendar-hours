import HoursCore
import Testing

@Suite("Show the hours summary of the month and the year")
struct MonthAndYearTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40, from: .january2027)
    }

    @Test
    mutating func `[SR-a8deef83b8d9/AK-cf7k] a month adds up its days`() throws {
        for day in Month.february2027.days.filter(\.weekday.isWorkingDay) {
            scenario.add("Project", on: day, at(9)..<at(16, 30))
        }
        let month = try scenario.shows(.month, of: .init(1, in: .february2027))
        #expect(month.actual == "150")
        #expect(month.target == "160")
    }

    @Test
    func `[SR-a8deef83b8d9/AK-txrj] a month of 21 weekdays has 168 target hours`() throws {
        #expect(try scenario.shows(.month, of: .monday).target == "168")
    }

    @Test
    mutating func `[SR-a8deef83b8d9/AK-q3rt] the day before a month does not count`() throws {
        scenario.addWork(on: .newYearsEve ... .newYear)
        #expect(try scenario.shows(.month, of: .monday).actual == "8")
    }

    @Test
    mutating func `[SR-83fc4a84af21/AK-yh1q] the day before a year does not count`() throws {
        scenario.addWork(on: .newYearsEve ... .newYear)
        #expect(try scenario.shows(.year, of: .monday).actual == "8")
    }

    @Test
    mutating func `[SR-83fc4a84af21/AK-ds7f] a year adds up its days`() throws {
        let days = Period(.year, containing: .monday).days.filter(\.weekday.isWorkingDay)
        for day in days.prefix(170) {
            scenario.add("Project", on: day, at(8)..<at(18))
        }
        let year = try scenario.shows(.year, of: .monday)
        #expect(days.count == 261)
        #expect(year.actual == "1,700")
        #expect(year.target == "2,088")
    }

    @Test
    mutating func `[SR-1f80bd1043c4/AK-v11d] a month has the hours of its weeks`() throws {
        scenario.addWork(on: [3, 10, 11].map { Day($0, in: .february2027) })
        let weeks = try [1, 8]
            .map { monday in
                try scenario.shows(.week, of: .init(monday, in: .february2027)).actual
            }
        #expect(weeks == ["8", "16"])
    }

    @Test
    mutating func `[SR-1f80bd1043c4/AK-s0mk] a year has the whole hours of its months`() throws {
        for day in Month.february2027.days.prefix(15) {
            scenario.add("Project", on: day, at(8)..<at(18))
        }
        scenario.add("Project", on: Month.march2027.first, 0..<at(22, 30))
        let months = try [Month.february2027, .march2027]
            .map { month in
                let period = Period(.month, containing: month.first)
                let summary = scenario.evaluation(of: period.days).summary(of: period)
                return HoursFormat.english.wholeHours(try #require(summary?.actual))
            }
        #expect(months == ["150", "23"])
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-a8deef83b8d9/AK-mmjh] [SR-83fc4a84af21/AK-nbwr] an event is cut`(
        unit: Period.Unit
    ) throws {
        scenario.add("Release", on: .newYearsEve, at(22)..<at(26))
        #expect(try scenario.shows(unit, of: .newYear).actual == "2")
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `[SR-a8deef83b8d9/AK-sj5y] [SR-83fc4a84af21/AK-c65g] no target applies before the first`(
        unit: Period.Unit
    ) throws {
        #expect(try scenario.shows(unit, of: .newYearsEve).target == nil)
    }
}
