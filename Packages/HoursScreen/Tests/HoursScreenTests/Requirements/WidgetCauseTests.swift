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
            widget.rows.isEmpty && widget.age == nil && widget.spoken == widget.note?.spoken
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

    @Test(arguments: [WidgetPage.Form.lockScreen, .roundMonth])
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
    mutating func `without days on site as well, and the cause has a line for the role`() throws {
        scenario.select("Commute", in: .commute, isSelected: false)
        scenario.removeCalendar(Scenario.vacation)
        let widget = try scenario.widget(.medium)
        #expect(widget.note?.text == "Vacation calendar missing")
        #expect(widget.rows.map(\.hours.behindActual) == ["h", "h", "h"])
        #expect(widget.rows.allSatisfy { $0.onSite == nil && $0.line == nil })
        #expect(widget.rows.first?.week?.target == nil && widget.rows.first?.week?.filled != nil)
    }
}
