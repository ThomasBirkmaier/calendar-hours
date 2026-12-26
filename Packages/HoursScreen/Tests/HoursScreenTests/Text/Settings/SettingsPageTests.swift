import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The sentences of the settings on 14 October 2026.
struct SettingsPageTests {
    private var scenario = Scenario()

    /// Returns the words to tap of the sentence with a number.
    private func words(_ sentence: Int) -> [SettingsSentence.Word] {
        scenario.settingsPage.sentences[sentence].words
    }

    @Test
    mutating func `everything that is set reads as one text`() throws {
        for other in ["Training", "Choir"] {
            scenario.addOther(other, 18..<20, on: scenario.today)
        }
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
                "Goal on site is [60%] a month", "[All] other calendars shown",
            ]
        )
        #expect(scenario.settingsPage.introduction == nil)
    }

    @Test
    mutating func `nothing set reads as a text as well`() {
        scenario.settings = SettingsDocument()
        #expect(
            scenario.sentences == [
                "Work is in [no calendar]", "Days off are in [no calendar]",
                "plus holidays from [no calendar]", "and days called [nothing]",
                "Days on site are [not counted]", "[No weekly target]",
            ]
        )
    }

    @Test
    func `the word whose choices are open says so`() {
        let page = { (question: Place.Question?) in
            SettingsPage(scenario.shown, question, scenario.facts, .british).sentences
        }
        #expect(page(nil).flatMap(\.words).allSatisfy { !$0.isOpen })
        for sentence in page(nil) {
            let open = page(sentence.id).flatMap(\.words).filter(\.isOpen)
            #expect(open.map(\.step) == [.tap(.settings(sentence.id))])
        }
        #expect(Set(page(nil).map(\.id)).count == 7)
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
                "0 days off from Holidays", "Holidays are in Holidays",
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
    mutating func `calendars stand in the order of the device, those that are missing at last`() {
        scenario.calendars = ["Projects", "Office", "Archive", Scenario.vacation]
        scenario.assign(.work, to: "Projects")
        #expect(words(0).first?.text == "Projects and Office")
        scenario.assign(.work, to: "Archive")
        #expect(words(0).first?.text == "Projects and 2 more")
        scenario.removeCalendar("Projects")
        #expect(words(0).first?.text == "Office and 2 more")
        scenario.assign(nil, to: "Archive")
        #expect(words(0).first?.text == "Office and Projects")
        // Before the first reading nobody knows the order.
        let unread = SettingsPage(scenario.shown, nil, scenario.unread, .british)
        #expect(unread.sentences[0].words.first?.text == "Office and Projects")
    }

    @Test
    mutating func `titles stand in the order in which the calendar has them`() {
        scenario.select("Bus", in: .commute)
        scenario.select("Unwell", in: .sickness)
        #expect([words(3), words(4)].map(\.first?.text) == ["Sick or Unwell", "Bus or Commute"])
        let monday = Day(12, 10, 2_026)
        scenario.add("Bus", on: monday, at(17)..<at(18))
        scenario.add("Commute", on: monday, at(7)..<at(8))
        scenario.add("Bus", on: monday.advanced(by: 1), at(6)..<at(7))
        scenario.addAllDay("Unwell", on: monday...monday, in: Scenario.work)
        #expect([words(3), words(4)].map(\.first?.text) == ["Unwell or Sick", "Commute or Bus"])
        scenario.add("Bus", on: Day(5, 1, 2_026), at(17)..<at(18))
        #expect(words(4).first?.text == "Bus or Commute")
    }

    @Test
    mutating func `calendars with one name are named once, and one without a name is told`() {
        for account in ["Cloud", "Mail"] {
            let calendar = CalendarDescription(title: "Office", account: account)
            scenario.settings.assign(.work, to: calendar, at: .now)
        }
        #expect(words(0).first?.text == "Office")
        scenario.assign(.vacation, to: " ")
        #expect(words(1).first?.text == "Vacation and No name")
    }

    @Test
    mutating func `one holiday is one day`() {
        let christmas = Day(25, 12, 2_026)
        scenario.addAllDay("Christmas Day", on: christmas...christmas, in: Scenario.holidays)
        scenario.select("Christmas Day", in: .holidays)
        #expect(scenario.sentences[2] == "plus [1 day] from [Holidays]")
        #expect(words(2).first?.spoken == "1 day off from Holidays")
    }

    @Test
    func `a list without a title is a whole sentence when it is spoken`() {
        var scenario = scenario
        scenario.settings = SettingsDocument()
        let spoken = scenario.settingsPage.sentences[3...4].flatMap(\.words).map(\.spoken)
        #expect(spoken == ["No title for sick days", "Days on site are not counted"])
    }

    @Test
    mutating func `a missing calendar is told and its days are not counted`() {
        #expect(words(0).map(\.isMissing) == [false])
        scenario.removeCalendar(Scenario.holidays)
        #expect(scenario.sentences[2] == "plus [days] from [Holidays]")
        #expect(words(2).map(\.isMissing) == [false, true])
        #expect(words(2).first?.spoken == "Days off from Holidays")
        #expect(words(2).last?.spoken == "Holidays are in Holidays, missing")
    }

    @Test
    mutating func `what is set can be read before the first reading and without access`() {
        let unread = scenario.unread
        let waiting = SettingsPage(scenario.shown, nil, unread, .british)
        scenario.access = .denied
        #expect(waiting == scenario.settingsPage)
        #expect(waiting.sentences[2].written == "plus [days] from [Holidays]")
        #expect(Set(waiting.sentences.flatMap(\.words).map(\.isMissing)) == [false])
    }

    @Test(arguments: [
        (Month(1, of: 2_026), "a week"), (Month(10, of: 2_026), "a week since October"),
        (Month(11, of: 2_025), "a week since November 2025"),
        // The earliest target also applies before its month.
        (Month(1, of: 2_027), "a week"),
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
    mutating func `a target that repeats the one before it changes no sentence`() throws {
        try scenario.setTarget(40, from: Month(1, of: 2_025))
        try scenario.setTarget(40, from: Month(1, of: 2_026))
        #expect(scenario.sentences[5] == "[40\u{202F}h] a week")
        try scenario.setTarget(36, from: Month(3, of: 2_026))
        try scenario.setTarget(36, from: Month(7, of: 2_026))
        try scenario.setTarget(36, from: Month(11, of: 2_026))
        #expect(scenario.sentences[5] == "[36\u{202F}h] a week since March")
    }

    @Test
    func `the numbers are written as the device does`() throws {
        var scenario = scenario
        try scenario.setTarget(38, 30)
        let page = SettingsPage(scenario.shown, nil, scenario.facts, .german)
        #expect(page.sentences[5].written == "[38,5\u{202F}h] a week")
    }
}
