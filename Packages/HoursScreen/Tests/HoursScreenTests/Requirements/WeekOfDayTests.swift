import HoursCore
import Testing

@testable import HoursScreen

/// The way from a day behind an attendance rate to its week.
struct WeekOfDayTests {
    private let scenario = Scenario()
    private let february = Day(10, 2, 2_027)

    /// Opens the attendance rate of the period around a day and chooses the day among its days.
    ///
    /// - Returns: The place to which this leads.
    private func choose(_ day: Day, of unit: Period.Unit) throws -> Place {
        var screen = Screen.on(day)
        screen.take(.tap(.attendance(unit)), at: start)
        let name = Formats.british.dates.dateWithWeekday(day)
        let days = scenario.attendance(of: .attendance(unit), at: screen.day(at: start))
        screen.take(try #require(days.first { $0.name == name }).step, at: start)
        return screen.place
    }

    @Test(arguments: [Period.Unit.month, .week])
    func `[SR-6c10351a5021/AK-xknh] [SR-6c10351a5021/AK-gwgx] the hours of its week open`(
        unit: Period.Unit
    ) throws {
        let place = try choose(february, of: unit)
        #expect(place.open == .hours(.week))
        #expect(place.period(.week).days == Day(8, 2, 2_027)...Day(14, 2, 2_027))
    }

    @Test
    func `[SR-6c10351a5021/AK-g1q0] a week of two years opens from its later month`() throws {
        let place = try choose(Day(1, 1, 2_027), of: .month)
        #expect(place.open == .hours(.week))
        #expect(place.period(.week).days == Day(28, 12, 2_026)...Day(3, 1, 2_027))
        #expect(place.period(.month).days == Month(1, of: 2_027).days)
    }

    @Test
    func `[SR-6c10351a5021/AK-v4gc] the rate of a year stays open`() throws {
        let place = try choose(february, of: .year)
        #expect(place.open == .attendance(.year))
        #expect(place.period(.year) == Period(.year, containing: february))
        #expect(place.period(.week).days == Day(8, 2, 2_027)...Day(14, 2, 2_027))
    }
}
