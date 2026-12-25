import HoursCore
import Testing

@testable import HoursScreen

/// The line of the days in the widgets.
struct WeekLineTests {
    private var scenario = Scenario()

    private var days: ClosedRange<Day> { Period(.week, containing: scenario.today).days }

    /// Returns the line of this week as a widget shows it.
    private func line(_ form: WidgetPage.Form = .small) throws -> WeekLine {
        try #require(try scenario.widget(form).rows.first?.week)
    }

    /// Returns a part of the line in the hours of an ordinary week.
    private func hours(_ part: Double) -> Double { (part * 44 * 100).rounded() / 100 }

    @Test(arguments: [WidgetPage.Form.small, .medium, .lockScreen])
    mutating func `the days stand one after the other, those on site filled`(
        form: WidgetPage.Form
    ) throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(days)
        let line = try line(form)
        #expect(line.blocks.map(\.letter) == ["M", "T", "W", "T", "F"])
        #expect(line.blocks.map(\.id) == days.prefix(5).map(\.self))
        #expect(line.blocks.map(\.isFilled) == [false, true, true, true, false])
        #expect(line.blocks.map { hours($0.length) } == [8.5, 7.5, 8, 7.25, 6.25])
        #expect(line.blocks.map { hours($0.start) } == [0, 8.5, 16, 24, 31.25])
        #expect(hours(line.filled) == 37.5 && line.target.map(hours) == 36)
    }

    @Test
    mutating func `more hours than fit fill the line`() throws {
        try scenario.setTarget(36)
        for day in days.prefix(3) { scenario.add("Project", on: day, 0..<at(24)) }
        #expect(try line().filled == 1 && line().target == 0.5)
    }

    @Test
    mutating func `a target that does not fit ends the line`() throws {
        try scenario.setTarget(60)
        scenario.add("Project", on: scenario.today, 0..<at(15))
        #expect(try line().target == 1 && line().blocks.map(\.length) == [0.25])
    }

    @Test
    mutating func `without target hours the line has no mark`() throws {
        #expect(try line() == line(.medium) && line().target == nil && line().blocks.isEmpty)
        try scenario.setTarget(40)
        scenario.addAllDay("Hiking", on: days)
        scenario.add("Project", on: scenario.today, at(9)..<at(11))
        #expect(try line().target == nil && line().blocks.count == 1)
    }

    @Test
    mutating func `a missing vacation calendar leaves the hours and the days on site`() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(days)
        scenario.removeCalendar(Scenario.vacation)
        #expect(try line().target == nil && line().blocks.count == 5)
        #expect(try line().blocks.map(\.isFilled) == [false, true, true, true, false])
    }

    @Test(arguments: [WidgetPage.Form.small, .medium, .lockScreen])
    mutating func `without days on site all are filled, and only a wide line has another scale`(
        form: WidgetPage.Form
    ) throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(days)
        scenario.events.removeAll { $0.title == EventTitle("Commute") }
        scenario.select("Commute", in: .commute, isSelected: false)
        let whole = try line(form)
        #expect(whole.blocks.map(\.isFilled) == Array(repeating: true, count: 5))
        // Below it stand a month and a year with their targets.
        let place = form == .medium ? Design.HoursLine.target : 36.0 / 44
        #expect(try abs(#require(whole.target) - place) < 1e-9)
        // A missing calendar changes nothing but the target.
        scenario.removeCalendar(Scenario.vacation)
        #expect(try line(form).blocks == whole.blocks && line(form).target == nil)
        // More hours than fit fill the line, and without a target it has room for the usual ones.
        for day in days { scenario.add("Focus", on: day, at(17)..<at(23)) }
        #expect(try line(form).filled == 1)
        try scenario.setTarget(0)
        scenario.events = []
        scenario.add("Focus", on: scenario.today, at(8)..<at(19))
        #expect(try line(form).filled == 0.25)
    }
}
