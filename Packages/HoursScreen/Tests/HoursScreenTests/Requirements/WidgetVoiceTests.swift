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
    mutating func `[SR-c7b9b036cd57/AK-d1yz] the week on the glass with its difference`() throws {
        scenario.assign(nil, to: Scenario.commute)
        scenario.today = Day(13, 1, 2_027)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
        #expect(
            try scenario.widget(.large).spoken == """
                This week, 11 to 17 January: actual 37.5 hours, target 36 hours, \
                1.5 hours over the target. Monday 8.5 hours, Tuesday 7.5 hours, \
                Wednesday 8 hours, Thursday 7.25 hours, Friday 6.25 hours
                """
        )
    }

    @Test
    func `[SR-c7b9b036cd57/AK-e4tn] the days on the glass with their hours`() throws {
        let days =
            "Tuesday 7.5 hours on site, Wednesday 8 hours on site, Thursday 7.25 hours on site"
        #expect(
            try scenario.widget(.large).spoken
                .hasSuffix(". Monday 8.5 hours, \(days), Friday 6.25 hours")
        )
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-d8hy] it speaks of the days on site and names itself once`()
        throws
    {
        scenario.add("Train", on: Day(13, 10, 2_026), at(18)..<at(20, 15), in: Scenario.commute)
        let week = """
            This week, 12 to 18 October: actual 37.5 hours, with the commute 42 hours, \
            target 36 hours, 60 percent on site, 1.5 hours over the target. Monday
            """
        #expect(try scenario.widget(.large).spoken.hasPrefix(week))
    }

    @Test
    func `in the large widget each week, the month and the year speak for themselves`() throws {
        let widget = try scenario.widget(.large)
        let weeks = ["Week 41, 5 to 11 October", "Week 40, 28 September to 4 October"]
        #expect(
            widget.list.prefix(2).map(\.spoken)
                == weeks.map { "\($0): actual 0 hours, target 36 hours" }
        )
        #expect(
            widget.rows.map(\.spoken) == [
                """
                October: actual 37.5 hours, target 158.4 hours, target up to today 72 hours, \
                60 percent on site
                """,
                """
                2026: actual 37.5 hours, target 1,879.2 hours, target up to today 1,476 hours, \
                60 percent on site
                """,
            ]
        )
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-bhzz] an earlier week speaks its dates and its hours`()
        throws
    {
        scenario.today = Day(13, 1, 2_027)
        scenario.addWork(from: Day(4, 1, 2_027), 38, 30)
        let words = "Week 1, 4 to 10 January: actual 38.5 hours, target 36 hours"
        #expect(try scenario.widget(.large).list.first?.spoken == words)
        #expect(try scenario.widget(.sevenWeeks).weeks.dropLast().last?.spoken == words)
    }

    @Test
    func `[SR-9fb78da611a2/AK-y9tm] on a German device every text is in English`() throws {
        let seen = scenario.time(on: scenario.today.advanced(by: 1), at(8))
        let widget = try scenario.widget(.medium, seen: seen, .german)
        #expect(widget.rows.map(\.name.title) == ["This week", "October", "2026"])
        #expect(widget.rows.first?.hours.actual == .known("37,5"))
        #expect(widget.age?.text == "As of Wed 12:00")
        #expect(widget.spoken.hasPrefix("This week, 12 to 18 October: actual 37,5 hours, target"))
        #expect(widget.spoken.hasSuffix("percent on site. As of Wednesday 12:00"))
        let large = try scenario.widget(.large, seen: seen, .german)
        #expect(large.glass?.name.title == "This week" && large.glass?.difference == "+1,5")
        #expect(large.list.map(\.label) == ["5 Oct", "28 Sep", "21 Sep", "14 Sep"])
        #expect(large.weeks.first?.line?.blocks.map(\.hours).last == "6,25")
    }
}
