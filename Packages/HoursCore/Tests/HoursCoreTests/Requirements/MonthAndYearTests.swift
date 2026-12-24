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
        #expect(month.actual == "150.0")
        #expect(month.target == "160.0")
    }

    @Test
    func `[SR-a8deef83b8d9/AK-txrj] a month of 21 weekdays has 168 target hours`() throws {
        #expect(try scenario.shows(.month, of: .monday).target == "168.0")
    }

    @Test
    mutating func `[SR-a8deef83b8d9/AK-q3rt] the day before a month does not count`() throws {
        scenario.addWork(on: .newYearsEve ... .newYear)
        #expect(try scenario.shows(.month, of: .monday).actual == "8.0")
    }

    @Test
    mutating func `[SR-83fc4a84af21/AK-yh1q] the day before a year does not count`() throws {
        scenario.addWork(on: .newYearsEve ... .newYear)
        #expect(try scenario.shows(.year, of: .monday).actual == "8.0")
    }

    @Test
    mutating func `[SR-83fc4a84af21/AK-ds7f] a year adds up its days`() throws {
        let days = Period(.year, containing: .monday).days.filter(\.weekday.isWorkingDay)
        for day in days.prefix(170) {
            scenario.add("Project", on: day, at(8)..<at(18))
        }
        let year = try scenario.shows(.year, of: .monday)
        #expect(days.count == 261)
        #expect(year.actual == "1,700.0")
        #expect(year.target == "2,088.0")
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-a8deef83b8d9/AK-mmjh] [SR-83fc4a84af21/AK-nbwr] an event is cut`(
        unit: Period.Unit
    ) throws {
        scenario.add("Release", on: .newYearsEve, at(22)..<at(26))
        #expect(try scenario.shows(unit, of: .newYear).actual == "2.0")
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `[SR-a8deef83b8d9/AK-sj5y] [SR-83fc4a84af21/AK-c65g] no target applies before the first`(
        unit: Period.Unit
    ) throws {
        #expect(try scenario.shows(unit, of: .newYearsEve).target == nil)
    }
}
