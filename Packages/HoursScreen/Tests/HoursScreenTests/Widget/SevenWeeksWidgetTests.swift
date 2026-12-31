import HoursCore
import Testing

@testable import HoursScreen

/// The columns and the days of the widget of seven weeks when something is missing or unusual.
struct SevenWeeksWidgetTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    init() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(Day(31, 8, 2_026)...Day(18, 10, 2_026))
    }

    private func widget() throws -> WidgetPage { try scenario.widget(.sevenWeeks) }

    @Test
    func `only this widget has days beside its figure`() throws {
        for form in WidgetPage.Form.allCases {
            #expect(try scenario.widget(form).days.count == (form == .sevenWeeks ? 5 : 0))
        }
    }

    @Test
    func `it says the same of the present week as the other large widget`() throws {
        let (calm, large) = (try widget(), try scenario.widget(.large))
        #expect(calm.glass == large.glass && calm.rows == large.rows)
        #expect(calm.spoken == large.spoken)
    }

    @Test
    mutating func `a long day makes the others lower`() throws {
        scenario.add("Focus", on: monday, at(18)..<at(21, 30))
        let days = try widget().days
        #expect(days.first?.height == 1 && days[1].height == 7.5 / 12)
    }

    @Test
    mutating func `a missing commute calendar leaves open which days are on site`() throws {
        scenario.removeCalendar(Scenario.commute)
        let widget = try widget()
        #expect(widget.note?.short == "Calendar missing" && widget.glass?.rateUnit == nil)
        #expect(widget.weeks.allSatisfy { $0.line?.target != nil && $0.line?.onSite == nil })
        #expect(widget.days.count == 5 && widget.days.allSatisfy { !$0.isAtHome })
        #expect(widget.rows.map(\.nameWithRate) == ["October", "2026"])
    }

    @Test
    mutating func `a missing vacation calendar takes the target and leaves the days on site`()
        throws
    {
        scenario.removeCalendar(Scenario.vacation)
        let widget = try widget()
        #expect(widget.weeks.allSatisfy { $0.line?.target == nil && $0.line?.onSite != nil })
        #expect(widget.days.map(\.isAtHome) == [true, false, false, false, true])
    }

    @Test
    func `before the first reading there are only names`() throws {
        let schedule = WidgetSchedule(readingAt: scenario.time, clock: scenario.clock, listing: 6)
        let entry = try #require(schedule.entries.first)
        let widget = WidgetPage(.sevenWeeks, at: entry, scenario.unread, .british)
        #expect(widget.weeks.map(\.label) == ["W36", "W37", "W38", "W39", "W40", "W41", "Now"])
        #expect(widget.weeks.allSatisfy { $0.line == nil && $0.reasons.isEmpty })
        #expect(widget.days.isEmpty && widget.rows.map(\.nameWithRate) == ["October", "2026"])
    }

    @Test
    mutating func `without a work calendar there is the cause alone`() throws {
        scenario.assign(nil, to: Scenario.work)
        let widget = try widget()
        #expect(widget.weeks.isEmpty && widget.days.isEmpty && widget.glass == nil)
        #expect(widget.note?.text == "Work calendar not chosen")
    }
}
