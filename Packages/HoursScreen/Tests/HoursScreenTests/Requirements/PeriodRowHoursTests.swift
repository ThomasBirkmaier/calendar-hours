import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The hours that the home screen shows for a month and a year.
struct PeriodRowHoursTests {
    private var scenario = Scenario()
    private let newYearsEve = Day(31, 12, 2_026)
    private let newYear = Day(1, 1, 2_027)
    private let february2027 = Month(2, of: 2_027)

    init() throws {
        scenario.today = Day(13, 1, 2_027)
        try scenario.setTarget(40, from: Month(1, of: 2_027))
    }

    @Test
    mutating func `[SR-a8deef83b8d9/AK-cf7k] a month shows its hours`() {
        scenario.addWork(lasting: at(7, 30), on: february2027.days.filter(\.weekday.isWorkingDay))
        let month = scenario.row(.month, of: february2027.first)
        #expect(month.name.title == "February")
        #expect(month.hours.actual == .known("150") && month.hours.target == .known("160"))
        #expect(month.hours.behindActual == "/ 160")
    }

    @Test
    func `[SR-a8deef83b8d9/AK-txrj] a month of 21 weekdays shows 168 target hours`() {
        #expect(scenario.row(.month).hours.target == .known("168"))
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-a8deef83b8d9/AK-q3rt] [SR-83fc4a84af21/AK-yh1q] only its own days count`(
        unit: Period.Unit
    ) {
        scenario.addWork(lasting: at(8), on: [newYearsEve, newYear])
        #expect(scenario.row(unit).hours.actual == .known("8"))
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-a8deef83b8d9/AK-mmjh] [SR-83fc4a84af21/AK-nbwr] an event is cut`(
        unit: Period.Unit
    ) {
        scenario.add("Release", on: newYearsEve, at(22)..<at(26))
        #expect(scenario.row(unit).hours.actual == .known("2"))
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-a8deef83b8d9/AK-sj5y] [SR-83fc4a84af21/AK-c65g] without a target is none`(
        unit: Period.Unit
    ) {
        scenario.settings.removeTarget(from: Month(1, of: 2_027), at: .now)
        let row = scenario.row(unit, of: newYearsEve)
        #expect(row.hours.target == .nothing && row.hours.behindActual == "h")
        #expect(row.line == HoursLine(filled: 0, target: nil))
    }

    @Test
    mutating func `[SR-83fc4a84af21/AK-ds7f] [SR-475354f2ee89/AK-x64k] a year shows its hours`() {
        let days = Period(.year, containing: newYear).days.filter(\.weekday.isWorkingDay)
        scenario.addWork(lasting: at(10), on: days.prefix(170))
        let year = scenario.row(.year, .american)
        #expect(days.count == 261 && year.name.title == "2027")
        #expect(year.hours.actual == .known("1,700") && year.hours.target == .known("2,088"))
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-ft6c] month and year show the same hours`() {
        scenario.addWork(lasting: at(22, 15), on: [february2027.first])
        let rows = [Period.Unit.month, .year].map { scenario.row($0, of: february2027.first) }
        #expect(rows.map(\.hours.actual) == [.known("22.3"), .known("22.3")])
    }

    @Test
    mutating func `[SR-b572f767c010/AK-kxtc] month and year say nothing about a difference`() {
        scenario.addWork(lasting: at(8), on: [february2027.first])
        let spoken = [Period.Unit.month, .year]
            .map { scenario.row($0, of: february2027.first).hours.spoken }
        #expect(
            spoken == [
                "February: actual 8 hours, target 160 hours",
                "2027: actual 8 hours, target 2,088 hours, target up to today 72 hours",
            ]
        )
    }
}
