import HoursCore
import Testing

@Suite("Show the hours summary of the month and the year")
struct MonthAndYearTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40, from: .january2027)
    }

    @Test
    mutating func `[SR-a8deef83b8d9/AK-cf7k] a month adds up its days`() {
        for day in Month.february2027.days.filter(\.weekday.isWorkingDay) {
            scenario.add("Project", on: day, at(9)..<at(16, 30))
        }
        let month = scenario.shows(.month, of: .init(1, in: .february2027))
        #expect(month.actual == "150.0")
        #expect(month.target == "160.0")
    }

    @Test
    func `[SR-a8deef83b8d9/AK-txrj] a month of 21 weekdays has 168 target hours`() {
        #expect(scenario.shows(.month, of: .monday).target == "168.0")
    }

    @Test
    mutating func `[SR-a8deef83b8d9/AK-q3rt] the day before a month does not count`() {
        scenario.addWork(on: .newYearsEve ... .newYear)
        #expect(scenario.shows(.month, of: .monday).actual == "8.0")
    }

    @Test
    mutating func `[SR-83fc4a84af21/AK-yh1q] the day before a year does not count`() {
        scenario.addWork(on: .newYearsEve ... .newYear)
        #expect(scenario.shows(.year, of: .monday).actual == "8.0")
    }

    @Test
    mutating func `[SR-83fc4a84af21/AK-ds7f] a year adds up its days`() {
        let days = Period.year(2_027).days.filter(\.weekday.isWorkingDay)
        for day in days.prefix(170) {
            scenario.add("Project", on: day, at(8)..<at(18))
        }
        let year = scenario.shows(.year, of: .monday)
        #expect(days.count == 261)
        #expect(year.actual == "1,700.0")
        #expect(year.target == "2,088.0")
    }
}
