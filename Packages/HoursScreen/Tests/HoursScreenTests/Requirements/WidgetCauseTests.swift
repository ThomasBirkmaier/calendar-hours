import HoursCore
import Testing

@testable import HoursScreen

/// What the widgets show when the calendars leave figures open.
struct WidgetCauseTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
    }

    /// The text of a widget that shows and speaks nothing else, or nil when it does.
    private func onlyText(_ form: WidgetPage.Form) throws -> String? {
        let widget = try scenario.widget(form)
        let isAlone =
            widget.rows.isEmpty && widget.glass == nil && widget.weeks.isEmpty
            && widget.age == nil && widget.spoken == widget.note?.spoken
        return isAlone ? widget.note?.text : nil
    }

    @Test(arguments: WidgetPage.Form.allCases)
    mutating func `[SR-fa15447615b1/AK-bt04] a missing access`(form: WidgetPage.Form) throws {
        scenario.access = .denied
        #expect(try onlyText(form) == "No calendar access")
    }

    @Test(arguments: WidgetPage.Form.allCases)
    mutating func `[SR-fa15447615b1/AK-s0xb] a missing work calendar`(form: WidgetPage.Form) throws
    {
        scenario.removeCalendar(Scenario.work)
        #expect(try onlyText(form) == "Work calendar missing")
    }

    @Test(arguments: [WidgetPage.Form.lockScreen, .roundMonth, .roundWeek])
    mutating func `[SR-fa15447615b1/AK-rhd4] the round widget has room for fewer words`(
        form: WidgetPage.Form
    ) throws {
        scenario.removeCalendar(Scenario.work)
        #expect(try onlyText(form) != nil)
        #expect(try scenario.widget(form).note?.short == "Calendar missing")
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-ghs0] VoiceOver names the calendar`() throws {
        scenario.removeCalendar(Scenario.work)
        let spoken = "Work calendar missing: Office"
        #expect(try scenario.widget(.small).spoken == spoken)
        #expect(scenario.elements().map(\.spoken).contains(spoken))
    }

    @Test(arguments: WidgetPage.Form.allCases)
    mutating func `[SR-fa15447615b1/AK-nrkh] no work calendar`(form: WidgetPage.Form) throws {
        scenario.assign(nil, to: Scenario.work)
        #expect(try onlyText(form) == "Work calendar not chosen")
    }

    @Test
    mutating func `without a vacation calendar the actual hours stay`() throws {
        scenario.removeCalendar(Scenario.vacation)
        let widget = try scenario.widget(.medium)
        #expect(widget.note?.text == "Vacation calendar missing")
        #expect(widget.rows.map(\.hours.actual) == Array(repeating: .known("37.5"), count: 3))
        #expect(widget.rows.map(\.hours.behindActual) == ["h", "h", "h"])
        let rates = widget.rows.compactMap(\.onSite?.rate.percent)
        #expect(rates.count == 3 && rates.allSatisfy { $0.content == nil })
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-qbp5] the Lock Screen says why the target is absent`()
        throws
    {
        scenario.removeCalendar(Scenario.vacation)
        let rectangle = try scenario.widget(.rectangle)
        #expect(rectangle.rows.map(\.hours.text) == ["37.5"])
        #expect(rectangle.rows.map(\.hours.behindActual) == ["h"])
        #expect(rectangle.note?.short == "Calendar missing")
        let widget = try scenario.widget(.lockScreen)
        #expect(widget.glance?.figure == "37.5" && widget.glance?.cause == "Calendar missing")
        #expect(widget.text == "37.5 h, calendar missing")
        #expect(widget.longText == "This week 37.5 h, calendar missing")
    }

    @Test
    mutating func `the Lock Screen keeps its target without a commute calendar`() throws {
        scenario.removeCalendar(Scenario.commute)
        let widget = try scenario.widget(.lockScreen)
        #expect(widget.glance?.label == "/ 40" && widget.glance?.cause == nil)
        #expect(widget.text == "This week 37.5 / 40" && widget.longText == nil)
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-hsp1] without a commute calendar the target stays`() throws {
        let known = try scenario.widget(.medium).rows
        scenario.removeCalendar(Scenario.commute)
        let widget = try scenario.widget(.medium)
        #expect(widget.note?.text == "Commute calendar missing")
        #expect(widget.note?.short == "Calendar missing")
        #expect(widget.rows.map(\.hours) == known.map(\.hours))
        #expect(widget.rows.map(\.hours.behindActual) == ["/ 40", "/ 176", "/ 2,088"])
        #expect(widget.rows.map(\.line) == known.map(\.line))
        #expect(widget.rows.first?.week?.target == known.first?.week?.target)
        #expect(widget.rows.allSatisfy { $0.onSite?.rate.percent.content == nil })
        #expect(widget.rows.allSatisfy { $0.onSite?.rate.percent != .nothing })
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-w713] in the large widget as well`() throws {
        scenario.removeCalendar(Scenario.commute)
        let widget = try scenario.widget(.large)
        let glass = try #require(widget.glass)
        #expect(widget.note?.text == "Commute calendar missing")
        #expect(glass.hours.text == "37.5" && glass.hours.behindActual == "/ 40")
        #expect(glass.difference == "−2.5" && glass.hours.withCommute == nil)
        #expect(glass.rateTitle == nil && glass.onSite?.rate.percent.content == nil)
        #expect(widget.rows.map(\.hours.behindActual) == ["/ 176", "/ 2,088"])
        #expect(widget.rows.allSatisfy { $0.onSite?.rate.percent.content == nil })
        #expect(
            widget.spoken == """
                This week, 12 to 18 October: actual 37.5 hours, target 40 hours, \
                2.5 hours under the target. Monday 8.5 hours, Tuesday 7.5 hours, \
                Wednesday 8 hours, Thursday 7.25 hours, Friday 6.25 hours. \
                Commute calendar missing: Commute
                """
        )
    }

    @Test
    mutating func `the small widget of the week then has the hours and says it at its foot`() throws
    {
        scenario.removeCalendar(Scenario.commute)
        let widget = try scenario.widget(.small)
        #expect(widget.rows.first?.hours.text == "37.5")
        #expect(widget.rows.first?.hours.behindActual == "/ 40")
        #expect(widget.note?.short == "Calendar missing")
        let words = "actual 37.5 hours, target 40 hours. Commute calendar missing: Commute"
        #expect(widget.spoken.hasSuffix(words))
    }

    @Test
    mutating func `without days on site as well, and the cause has a line for the role`() throws {
        scenario.assign(nil, to: Scenario.commute)
        scenario.removeCalendar(Scenario.vacation)
        let widget = try scenario.widget(.medium)
        #expect(widget.note?.text == "Vacation calendar missing")
        #expect(widget.rows.map(\.hours.behindActual) == ["h", "h", "h"])
        #expect(widget.rows.allSatisfy { $0.onSite == nil && $0.line == nil })
        #expect(widget.rows.first?.week?.target == nil && widget.rows.first?.week?.filled != nil)
    }
}
