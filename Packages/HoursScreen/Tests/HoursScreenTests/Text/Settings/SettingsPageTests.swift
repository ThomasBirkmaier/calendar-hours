import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The sentences of the settings on 14 October 2026.
struct SettingsPageTests {
    private var scenario = Scenario()

    /// Returns the words to tap of the sentence with a number.
    private func words(_ sentence: Int) -> [SettingsSentence.Word] {
        SettingsPage(scenario.settings, scenario.facts, .british).sentences[sentence].words
    }

    @Test
    mutating func `everything that is set reads as one text`() throws {
        for (title, day) in [("New Year", Day(1, 1, 2_026)), ("Good Friday", Day(3, 4, 2_026))] {
            scenario.addAllDay(title, on: day...day, in: Scenario.holidays)
            scenario.select(title, in: .holidays)
        }
        try scenario.setTarget(40)
        try scenario.setTarget(36, from: Month(7, of: 2_026))
        try scenario.apply(scenario.goal.toggle.change)
        #expect(
            scenario.sentences == [
                "Work is in [Office]", "Days off are in [Vacation]",
                "plus [2 days] from [Holidays]", "and days called [Sick]",
                "On site when I see [Commute]", "[36\u{202F}h] a week since July",
                "Goal on site is [60\u{202F}%] a month",
            ]
        )
        #expect(SettingsPage(scenario.settings, scenario.facts, .british).done == "Done")
    }

    @Test
    mutating func `nothing set reads as a text as well`() {
        scenario.settings = SettingsDocument()
        #expect(
            scenario.sentences == [
                "Work is in [no calendar]", "Days off are in [no calendar]",
                "plus holidays from [no calendar]", "and days called [nothing]",
                "On site when I see [nothing]", "[No weekly target]", "Goal on site is [off]",
            ]
        )
    }

    @Test
    mutating func `each word opens its question and is a whole sentence for VoiceOver`() throws {
        try scenario.setTarget(37, 30)
        try scenario.apply(scenario.goal.toggle.change)
        let words = (0..<7).flatMap(words)
        #expect(
            words.map(\.step) == [
                .tap(.settings(.calendars(.work))), .tap(.settings(.calendars(.vacation))),
                .tap(.settings(.titles(.holidays))), .tap(.settings(.calendars(.holidays))),
                .tap(.settings(.titles(.sickness))), .tap(.settings(.titles(.commute))),
                .tap(.settings(.targets)), .tap(.settings(.goal)),
            ]
        )
        #expect(
            words.map(\.spoken) == [
                "Work is in Office", "Days off are in Vacation",
                "Days off are no days from Holidays", "Holidays are in Holidays",
                "Days off are days called Sick", "On site when I see Commute",
                "37.5 hours a week", "Goal on site is 60 percent a month",
            ]
        )
    }

    @Test
    mutating func `two names are joined and more are counted`() {
        scenario.assign(.work, to: "Shifts")
        scenario.select("Bus", in: .commute)
        #expect(words(0).first?.text == "Office and Shifts")
        #expect(words(4).first?.text == "Bus or Commute")
        scenario.assign(.work, to: "Projects")
        scenario.select("Train", in: .commute)
        scenario.select("Drive", in: .commute)
        #expect(words(0).first?.text == "Office and 2 more")
        #expect(words(4).first?.text == "Bus or 3 more")
    }

    @Test
    mutating func `one holiday is one day`() {
        let christmas = Day(25, 12, 2_026)
        scenario.addAllDay("Christmas Day", on: christmas...christmas, in: Scenario.holidays)
        scenario.select("Christmas Day", in: .holidays)
        #expect(scenario.sentences[2] == "plus [1 day] from [Holidays]")
    }

    @Test
    mutating func `a missing calendar is told and its days are not counted`() {
        #expect(words(0).map(\.isMissing) == [false])
        scenario.removeCalendar(Scenario.holidays)
        #expect(scenario.sentences[2] == "plus [days] from [Holidays]")
        #expect(words(2).map(\.isMissing) == [false, true])
        #expect(words(2).last?.spoken == "Holidays are in Holidays, missing")
    }

    @Test
    mutating func `what is set can be read before the first reading and without access`() {
        let settings = scenario.settings
        let waiting = SettingsPage(settings, Facts(nil, at: scenario.moment), .british)
        scenario.access = .denied
        #expect(waiting.sentences == SettingsPage(settings, scenario.facts, .british).sentences)
        #expect(waiting.sentences[2].written == "plus [days] from [Holidays]")
        #expect(Set(waiting.sentences.flatMap(\.words).map(\.isMissing)) == [false])
    }

    @Test(arguments: [
        (Month(1, of: 2_026), "a week"), (Month(10, of: 2_026), "a week since October"),
        (Month(11, of: 2_025), "a week since November 2025"),
        (Month(1, of: 2_027), "a week from January 2027"),
    ])
    mutating func `the target of today says since when it applies`(month: Month, span: String)
        throws
    {
        let isFirst = month == Month(1, of: 2_026) || month > scenario.today.month
        if !isFirst { try scenario.setTarget(40, from: Month(1, of: 2_025)) }
        try scenario.setTarget(36, from: month)
        #expect(scenario.sentences[5] == "[36\u{202F}h] \(span)")
    }

    @Test
    func `the numbers are written as the device does`() throws {
        var scenario = scenario
        try scenario.setTarget(38, 30)
        let formats = Formats(locale: Locale(identifier: "de_DE"))
        let page = SettingsPage(scenario.settings, scenario.facts, formats)
        #expect(page.sentences[5].written == "[38,5\u{202F}h] a week")
    }
}
