import HoursCore
import Testing

@testable import HoursScreen

/// What VoiceOver speaks when it comes to a widget, and the language of its texts.
struct WidgetVoiceTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
    }

    @Test(arguments: [WidgetPage.Form.small, .lockScreen])
    func `[SR-c7b9b036cd57/AK-tdtg] the hours of the week`(form: WidgetPage.Form) throws {
        #expect(
            try scenario.widget(form).spoken
                == "This week, 12 to 18 October: actual 37.5 hours, target 36 hours"
        )
    }

    @Test
    func `[SR-9fb78da611a2/AK-y9tm] on a German device every text is in English`() throws {
        let seen = scenario.time(on: scenario.today.advanced(by: 1), at(8))
        let widget = try scenario.widget(.medium, seen: seen, region: "de_DE")
        #expect(widget.rows.map(\.name.title) == ["This week", "October", "2026"])
        #expect(widget.rows.first?.hours.actual == .known("37,5"))
        #expect(widget.age?.text == "As of Wed, 12:00")
        #expect(widget.spoken.hasPrefix("This week, 12 to 18 October: actual 37,5 hours, target"))
        #expect(widget.spoken.hasSuffix("percent on site. As of Wednesday, 12:00"))
    }
}
