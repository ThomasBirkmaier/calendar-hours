import HoursCore
import Testing

@testable import HoursScreen

/// The way from an opened month or year to the days of one of its weeks.
struct WeekOfPeriodTests {
    private var scenario = Scenario()

    init() {
        scenario.today = Day(20, 1, 2_027)
    }

    /// Returns a day of the opened week that is reached from an opened month or year.
    ///
    /// The person first goes to the period around the day.
    private func row(of day: Day, from unit: Period.Unit) throws -> DayRow {
        var screen = Screen.on(scenario.today)
        screen.take(.tap(.hours(unit)), at: start)
        screen.take(.visit(week: Weeks.number(of: Day(15, in: day.month))), at: start)
        #expect(screen.place.period(unit) == Period(unit, containing: day))
        // A year shows its months, and the strip leads on to each week.
        let week = Weeks.number(of: day)
        let parts = scenario.parts(of: .hours(unit), at: screen.place.day)
        let steps = unit == .month ? parts.map(\.step) : [.visit(week: week)]
        screen.take(try #require(steps.first { $0 == .visit(week: week) }), at: start)
        screen.take(.tap(.hours(.week)), at: start)
        #expect(screen.place.open == .hours(.week))
        let rows = scenario.days(of: screen.place.day)
        return try #require(rows.first { $0.step == .day(day) })
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-1135282adb2a/AK-n4k6] [SR-1135282adb2a/AK-sd05] to a week of the period`(
        unit: Period.Unit
    ) throws {
        let day = Day(10, 2, 2_027)
        scenario.add("Project work", on: day, at(9)..<at(17))
        let row = try row(of: day, from: unit)
        #expect(row.number == "10" && row.hours == .known("8"))
        #expect(scenario.page(of: day).events.content?.map(\.title) == ["Project work"])
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-1135282adb2a/AK-v5wg] [SR-1135282adb2a/AK-ngk6] to a week of two years`(
        unit: Period.Unit
    ) throws {
        let day = Day(1, 1, 2_027)
        scenario.add("Release", on: day, 0..<at(2))
        let row = try row(of: day, from: unit)
        #expect(row.number == "1" && row.hours == .known("2"))
        #expect(scenario.page(of: day).events.content?.map(\.title) == ["Release"])
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-sy0v] to a holiday from the target hours of its month`()
        throws
    {
        let goodFriday = Day(26, 3, 2_027)
        scenario.select("Good Friday", in: .holidays)
        scenario.addAllDay("Good Friday", on: goodFriday...goodFriday, in: Scenario.holidays)
        let reason = try row(of: goodFriday, from: .month).dayOff
        #expect(reason?.title == "Good Friday" && reason?.kind == "Holiday")
    }

    @Test
    mutating func `[SR-9ff76a83f7a6/AK-c7k6] to a vacation from the target hours of its year`()
        throws
    {
        let day = Day(10, 2, 2_027)
        scenario.addAllDay("Hiking", on: day...day)
        let reason = try row(of: day, from: .year).dayOff
        #expect(reason?.title == "Hiking" && reason?.kind == "Vacation")
    }

    @Test
    func `[SR-61dedd443d7a/AK-qq2v] a week of today opens the month of today`() {
        var screen = Screen.on(Day(14, 10, 2_026))
        screen.take(.tap(.hours(.month)), at: start)
        screen.take(.move(-1), at: start)
        #expect(screen.place.period(.month) == Period(.month, containing: Day(1, 9, 2_026)))
        let week = Weeks.number(of: Day(28, 9, 2_026))
        screen.take(.visit(week: week), at: start)
        #expect(Weeks.number(of: screen.place.day) == week)
        #expect(screen.place.open == .hours(.month))
        #expect(screen.place.period(.month) == Period(.month, containing: Day(1, 10, 2_026)))
    }
}
