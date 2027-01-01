import HoursCore
import Testing

@testable import HoursScreen

/// The calm widget with the present week and the six before it as columns.
struct SevenWeeksTests {
    private var scenario = Scenario()
    private let thisMonday = Day(11, 1, 2_027)
    private let lastMonday = Day(4, 1, 2_027)

    init() {
        scenario.today = Day(13, 1, 2_027)
    }

    private func widget() throws -> WidgetPage { try scenario.widget(.sevenWeeks) }

    /// Returns the line of each week, from the left to the right.
    private func lines() throws -> [WeekLine?] { try widget().weeks.map(\.line) }

    /// Returns a part of the highest column in the hours of an ordinary week.
    private func hours(_ part: Double) -> Double { (part * 44 * 100).rounded() / 100 }

    @Test
    mutating func `[SR-0b31f54cc705/AK-hps5] the current week with its hours`() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(thisMonday...thisMonday.advanced(by: 6))
        let glass = try #require(try widget().glass)
        #expect(glass.name.title == "This week" && glass.subtitle == "11 – 17 Jan")
        #expect(glass.hours.text == "37.5" && glass.hours.behindActual == "/ 36")
    }

    @Test
    func `[SR-0b31f54cc705/AK-q7w8] a column for each of the seven weeks with its name`() throws {
        let weeks = try widget().weeks
        let mondays = [
            Day(30, 11, 2_026), Day(7, 12, 2_026), Day(14, 12, 2_026), Day(21, 12, 2_026),
            Day(28, 12, 2_026), lastMonday, thisMonday,
        ]
        #expect(weeks.map(\.id) == mondays.map(Weeks.number))
        #expect(weeks.map(\.label) == ["W49", "W50", "W51", "W52", "W53", "W1", "Now"])
        #expect(weeks.map(\.isNow) == [false, false, false, false, false, false, true])
        #expect(weeks.map(\.place) == (0...6).map { .column($0, isRead: $0 == 6) })
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-s25c] twice the hours are twice as high`() throws {
        scenario.addWork(from: lastMonday, 20)
        scenario.addWork(from: thisMonday, 40)
        let heights = try lines().suffix(2).compactMap { $0?.filled }
        #expect(heights.map(hours) == [20, 40])
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-yr67] the target is lower in a week with a day off`() throws
    {
        try scenario.setTarget(36)
        scenario.addAllDay("Hiking", on: thisMonday...thisMonday)
        let targets = try lines().suffix(2).compactMap { $0?.target }
        #expect(targets.map(hours) == [36, 28.8])
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-z2c9] the part of a week on days on site`() throws {
        let days = Array(repeating: at(8), count: 5)
        scenario.addWeek(from: lastMonday, days, onSite: [.tuesday, .friday])
        let line = try #require(try lines()[5])
        #expect(try abs(#require(line.onSite) / line.filled - 0.4) < 1e-9)
        #expect(try lines()[6]?.onSite == 0)
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-vv50] a bar for each day, and a dot for one without hours`()
        throws
    {
        scenario.addWeek(from: thisMonday, [at(9), at(4, 30), at(6), at(3)], onSite: [.tuesday])
        let days = try widget().days
        #expect(days.map(\.id) == Array(thisMonday...thisMonday.advanced(by: 4)))
        #expect(days.map(\.letter) == ["M", "T", "W", "T", "F"])
        #expect(days.map(\.height) == [1, 0.5, 6.0 / 9, 3.0 / 9, 0])
        #expect(days.map(\.isToday) == [false, false, true, false, false])
        #expect(days.map(\.isAtHome) == [true, false, true, true, false])
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-g14x] a Saturday with hours has a bar as well`() throws {
        scenario.addWeek(from: thisMonday, [at(9), at(9), at(9), at(9), at(9), at(3)])
        #expect(try widget().days.map(\.letter) == ["M", "T", "W", "T", "F", "S"])
        #expect(try widget().days.last?.height == 3.0 / 9)
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-jvmj] the reason of a week off in the place of its days`()
        throws
    {
        scenario.addAllDay("Ski trip", on: thisMonday...thisMonday.advanced(by: 4))
        let widget = try widget()
        let week = try #require(widget.weeks.last)
        #expect(week.reasons == ["Ski trip"] && week.line == nil && widget.days.isEmpty)
        #expect(widget.glass?.hours.text == "Off")
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-dchw] the rates of the week, the month and the year`() throws
    {
        // 3 of 5 days on site in the week, 10 of 17 in the month, and 17 of 27 in the year.
        scenario.today = Day(23, 10, 2_026)
        let september = (Day(17, 9, 2_026)...Day(30, 9, 2_026)).filter(\.weekday.isWorkingDay)
        let october = (Day(1, 10, 2_026)...scenario.today).filter(\.weekday.isWorkingDay)
        for day in september + october { scenario.addWork(lasting: at(8), on: [day]) }
        let onSite = september.prefix(7) + october.prefix(7) + october.suffix(3)
        for day in onSite { scenario.addCommute(on: day) }
        let widget = try widget()
        #expect(widget.glass?.onSite?.rate.percent == .known("60%"))
        #expect(widget.rows.map(\.name.title) == ["October", "2026"])
        #expect(widget.glass?.rateUnit == "on site")
        #expect(widget.rows.map(\.nameWithRate) == ["October · 59% on site", "2026 · 63% on site"])
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-g6jg] without days on site all look alike`() throws {
        scenario.addOrdinaryDays(Day(30, 11, 2_026)...thisMonday.advanced(by: 6))
        #expect(try lines().allSatisfy { $0?.onSite != nil })
        scenario.assign(nil, to: Scenario.commute)
        let widget = try widget()
        #expect(widget.glass?.onSite == nil && widget.glass?.rateUnit == nil)
        #expect(widget.rows.map(\.nameWithRate) == ["January", "2027"])
        #expect(widget.weeks.allSatisfy { $0.line != nil && $0.line?.onSite == nil })
        #expect(widget.days.count == 5 && widget.days.allSatisfy { !$0.isAtHome })
    }

    @Test
    mutating func `[SR-0b31f54cc705/AK-kqhn] the hours of the month and of the year`() throws {
        try scenario.setTarget(36)
        scenario.today = Day(13, 10, 2_026)
        scenario.addWork(from: Day(5, 1, 2_026), 1_274, 30)
        scenario.addWork(from: Day(5, 10, 2_026), 152, 48)
        scenario.addAllDay("Hiking", on: Day(23, 10, 2_026)...Day(23, 10, 2_026))
        let rows = try widget().rows
        #expect(rows.map(\.hours.text) == ["152.8", "1,427.3"])
        #expect(rows.map(\.hours.behindActual) == ["/ 151.2", "/ 1,872"])
    }
}
